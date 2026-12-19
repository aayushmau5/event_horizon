defmodule EventHorizon.Pulse do
  @moduledoc """
  Owns the live numbers shown to every visitor: online count, total visits,
  daily visits, jukebox listeners, and per-post readers and views.

  It is the only subscriber to presence diffs, blog stats updates and chat
  messages. A change is broadcast through the channel fastlane right away,
  then at most once per `@min_interval` while changes keep coming, so a
  burst of visitors does not wake every open page for each one.
  The latest values are kept in ETS for cheap reads on mount and join.
  """

  use GenServer

  alias EventHorizon.ChatAmbient
  alias EventHorizon.Presence
  alias EventHorizon.PubSubContract
  alias EventHorizon.VisitHistory
  alias EhaPubsubMessages.Analytics.SiteStatRequest
  alias EhaPubsubMessages.Presence.{BlogPresence, PresenceRequest, SitePresence}
  alias EhaPubsubMessages.Stats.{BlogUpdated, SiteUpdated}
  alias EhaPubsubMessages.Topics

  @pubsub EventHorizon.PubSub
  @topic "pulse"
  @site_topic "presence:site"
  @jukebox_topic "presence:jukebox"
  @table __MODULE__
  @chat_topic "chat:lobby"
  @min_interval 250
  @empty_snapshot %{online: 0, visits: nil, listeners: 0}
  @empty_blog %{visits: 1, likes: 0, comments: []}
  @empty_blog_live %{viewers: 0, visits: 1}

  def start_link(opts) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  def topic, do: @topic
  def site_topic, do: @site_topic
  def jukebox_topic, do: @jukebox_topic
  def chat_topic, do: @chat_topic
  def blog_topic(slug), do: "pulse:blog:" <> slug
  def blog_presence_topic(slug), do: "presence:blog:" <> slug
  def blog_content_topic(slug), do: "pulse:blog_content:" <> slug

  @doc """
  Returns the latest site snapshot without calling the Pulse process.
  """
  def snapshot, do: lookup(:snapshot, @empty_snapshot)

  # Keep the history out of frequent presence broadcasts.
  def history, do: lookup(:history, [])

  @doc """
  Returns the readers and views of a post.
  """
  def blog_live(slug), do: lookup({:blog_live, slug}, @empty_blog_live)

  @doc """
  Returns the likes and comments of a post.
  """
  def blog(slug), do: lookup({:blog, slug}, @empty_blog)

  @doc """
  Returns whether stats for a post have arrived from the Accumulator.
  """
  def blog_cached?(slug) do
    :ets.member(@table, {:blog, slug})
  rescue
    ArgumentError -> false
  end

  defp lookup(key, default) do
    case :ets.lookup(@table, key) do
      [{^key, value}] -> value
      [] -> default
    end
  rescue
    ArgumentError -> default
  end

  @impl true
  def init(_opts) do
    :ets.new(@table, [:named_table, :protected, read_concurrency: true])
    :ets.insert(@table, {:snapshot, @empty_snapshot})

    slugs = Enum.map(EventHorizon.Blog.all_articles(), & &1.slug)

    [@site_topic, @jukebox_topic, @chat_topic]
    |> Enum.concat(Enum.map(slugs, &blog_presence_topic/1))
    |> Enum.concat(Enum.map(slugs, &Topics.blog_stats(slug: &1)))
    |> Enum.concat(Enum.map([SiteUpdated, PresenceRequest], & &1.topic()))
    |> Enum.uniq()
    |> Enum.each(&Phoenix.PubSub.subscribe(@pubsub, &1))

    state = %{
      snapshot: @empty_snapshot,
      published: @empty_snapshot,
      slugs: slugs,
      blogs: %{},
      blog_live: %{},
      pending: MapSet.new(),
      last_published: %{}
    }

    {:ok, state, {:continue, :request_stats}}
  end

  @impl true
  def handle_continue(:request_stats, state) do
    PubSubContract.publish!(@pubsub, SiteStatRequest.new!(%{}))
    send(self(), :refresh_history)
    {:noreply, state}
  end

  @impl true
  def handle_info(:refresh_history, state) do
    owner = self()

    Task.Supervisor.start_child(EventHorizon.TaskSupervisor, fn ->
      send(owner, {:visit_history, VisitHistory.fetch()})
    end)

    Process.send_after(self(), :refresh_history, if(history() == [], do: 5_000, else: 60_000))
    {:noreply, state}
  end

  def handle_info({:visit_history, result}, state) do
    previous = history()
    days = VisitHistory.resolve(result, previous, Date.utc_today())

    if days != previous do
      :ets.insert(@table, {:history, days})
      Phoenix.Channel.Server.local_broadcast(@pubsub, @topic, "history", %{days: days})
    end

    if days != [] and state.snapshot.visits == nil do
      PubSubContract.publish!(@pubsub, SiteStatRequest.new!(%{}))
    end

    {:noreply, state}
  end

  def handle_info(
        %Phoenix.Socket.Broadcast{event: "presence_diff", topic: "presence:blog:" <> slug},
        state
      ) do
    {:noreply, schedule(state, {:blog, slug})}
  end

  def handle_info(%Phoenix.Socket.Broadcast{event: "presence_diff"}, state) do
    {:noreply, schedule(state, :site)}
  end

  def handle_info(%SiteUpdated{visits: visits}, state) do
    state = %{state | snapshot: %{state.snapshot | visits: visits}}
    {:noreply, schedule(state, :site)}
  end

  def handle_info({:chat_message, %{kind: :ambient}}, state), do: {:noreply, state}

  def handle_info({:chat_message, _message}, state) do
    Phoenix.Channel.Server.local_broadcast(@pubsub, @topic, "chat", %{})
    {:noreply, state}
  end

  def handle_info(%BlogUpdated{slug: slug} = update, state) do
    previous = Map.get(state.blogs, slug)
    blog = %{visits: update.visits, likes: update.likes, comments: update.comments}
    :ets.insert(@table, {{:blog, slug}, blog})
    announce_activity(slug, previous, blog)

    if previous == nil or Map.delete(previous, :visits) != Map.delete(blog, :visits) do
      Phoenix.PubSub.local_broadcast(
        @pubsub,
        blog_content_topic(slug),
        {:blog_content, %{likes: blog.likes, comments: blog.comments}}
      )
    end

    {:noreply, schedule(%{state | blogs: Map.put(state.blogs, slug, blog)}, {:blog, slug})}
  end

  def handle_info(%PresenceRequest{type: :site}, state) do
    PubSubContract.publish!(@pubsub, SitePresence.new!(count: count_online()))
    {:noreply, state}
  end

  def handle_info(%PresenceRequest{type: :blog}, state) do
    Enum.each(state.slugs, fn slug ->
      count = count_readers(slug)

      if count > 0 do
        PubSubContract.publish!(@pubsub, BlogPresence.new!(slug: slug, count: count))
      end
    end)

    {:noreply, state}
  end

  def handle_info({:publish, key}, state) do
    state = %{
      state
      | pending: MapSet.delete(state.pending, key),
        last_published: Map.put(state.last_published, key, now())
    }

    {:noreply, publish(key, state)}
  end

  def handle_info(_msg, state), do: {:noreply, state}

  defp schedule(state, key) do
    if MapSet.member?(state.pending, key) do
      state
    else
      delay =
        case Map.fetch(state.last_published, key) do
          {:ok, at} -> max(at + @min_interval - now(), 0)
          :error -> 0
        end

      Process.send_after(self(), {:publish, key}, delay)
      %{state | pending: MapSet.put(state.pending, key)}
    end
  end

  defp now, do: System.monotonic_time(:millisecond)

  defp announce_activity(_slug, nil, _blog), do: :ok

  defp announce_activity(slug, previous, blog) do
    if blog.likes > previous.likes, do: ChatAmbient.liked(slug)
    if length(blog.comments) > length(previous.comments), do: ChatAmbient.commented(slug)
    :ok
  end

  defp publish(:site, state) do
    snapshot = %{state.snapshot | online: count_online(), listeners: count_listeners()}

    if snapshot.online != state.published.online do
      PubSubContract.publish!(@pubsub, SitePresence.new!(count: snapshot.online))
    end

    if snapshot != state.published do
      :ets.insert(@table, {:snapshot, snapshot})
      Phoenix.Channel.Server.local_broadcast(@pubsub, @topic, "stats", snapshot)
    end

    %{state | snapshot: snapshot, published: snapshot}
  end

  defp publish({:blog, slug}, state) do
    live = %{viewers: count_readers(slug), visits: blog(slug).visits}
    previous = Map.get(state.blog_live, slug)

    if previous == nil or live.viewers != previous.viewers do
      PubSubContract.publish!(@pubsub, BlogPresence.new!(slug: slug, count: live.viewers))
    end

    if live != previous do
      :ets.insert(@table, {{:blog_live, slug}, live})
      Phoenix.Channel.Server.local_broadcast(@pubsub, blog_topic(slug), "stats", live)
    end

    %{state | blog_live: Map.put(state.blog_live, slug, live)}
  end

  defp count_online do
    @site_topic |> Presence.list() |> map_size()
  end

  defp count_readers(slug) do
    slug |> blog_presence_topic() |> Presence.list() |> map_size()
  end

  defp count_listeners do
    @jukebox_topic
    |> Presence.list()
    |> Enum.count(fn {_key, %{metas: metas}} ->
      Enum.any?(metas, fn meta -> Map.get(meta, :tracks, []) != [] end)
    end)
  end
end
