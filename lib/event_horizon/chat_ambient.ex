defmodule EventHorizon.ChatAmbient do
  @moduledoc """
  Posts ambient lines into the chat when someone starts reading, likes or
  comments on a post.

  Lines are rate limited so they never drown out visitor messages: one
  line per `@global_gap` overall, and one reading line per post per
  `@reading_gap`. Extra events are dropped.
  """

  use GenServer

  alias EventHorizon.Blog
  alias EventHorizon.Chat

  @global_gap :timer.seconds(30)
  @reading_gap :timer.minutes(10)

  def start_link(opts) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  def reading(slug), do: GenServer.cast(__MODULE__, {:event, :reading, slug})
  def liked(slug), do: GenServer.cast(__MODULE__, {:event, :liked, slug})
  def commented(slug), do: GenServer.cast(__MODULE__, {:event, :commented, slug})

  @impl true
  def init(_opts) do
    {:ok, %{last_at: nil, last_reading: %{}}}
  end

  @impl true
  def handle_cast({:event, event, slug}, state) do
    now = System.monotonic_time(:millisecond)
    article = Blog.get_blog(slug)

    if article && !article.draft && allowed?(state, event, slug, now) do
      Chat.publish(build(event, article))
      {:noreply, record(state, event, slug, now)}
    else
      {:noreply, state}
    end
  end

  defp allowed?(state, event, slug, now) do
    since?(state.last_at, @global_gap, now) and
      (event != :reading or since?(Map.get(state.last_reading, slug), @reading_gap, now))
  end

  defp since?(nil, _gap, _now), do: true
  defp since?(at, gap, now), do: now - at >= gap

  defp record(state, :reading, slug, now) do
    %{state | last_at: now, last_reading: Map.put(state.last_reading, slug, now)}
  end

  defp record(state, _event, _slug, now), do: %{state | last_at: now}

  defp build(event, article) do
    %{
      id: Chat.new_id(),
      kind: :ambient,
      user_id: nil,
      username: nil,
      admin: false,
      text: text(event),
      link: %{title: article.title, path: "/blog/" <> article.slug},
      at: DateTime.utc_now()
    }
  end

  defp text(:reading), do: "someone started reading"
  defp text(:liked), do: "someone liked"
  defp text(:commented), do: "someone commented on"
end
