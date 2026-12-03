defmodule EventHorizonWeb.BlogComponents.Poll do
  @moduledoc """
  An Interactive poll component for blog posts.
  Specifically made for "nextjs-to-phoenix" blog.

  ## Usage

      <%= live_render(@socket, EventHorizonWeb.BlogComponents.Poll, id: "poll-live") %>

  ## Important

  When using `live_render` in markdown, avoid using an `id` that matches any
  heading anchor (e.g., `# Poll` generates `id="poll"`). This causes the LiveView
  to be incorrectly nested inside the heading's anchor tag.
  """
  use EventHorizonWeb, :live_view

  alias EventHorizon.ClientIP
  alias EventHorizon.PubSubContract
  alias EventHorizon.RateLimiter

  @pubsub EventHorizon.PubSub
  @vote_window :timer.hours(24)

  @impl true
  def mount(_params, session, socket) do
    results = [
      %{name: "Phoenix LiveView", key: "phx", votes: 0},
      %{name: "NextJS", key: "next", votes: 0}
    ]

    keys = Enum.map(results, & &1.key)

    if connected?(socket) do
      PubSubContract.subscribe!(@pubsub, EhaPubsubMessages.PollResult)
      request_current_votes(keys)
    end

    {:ok,
     assign(socket,
       results: results,
       keys: keys,
       voted_for: nil,
       client_ip: ClientIP.from_session(session),
       total_votes: calculate_total_votes(results)
     )}
  end

  @impl true
  def handle_event("vote", %{"key" => key}, socket) do
    if socket.assigns.voted_for || key not in socket.assigns.keys do
      {:noreply, socket}
    else
      if vote_allowed?(socket), do: cast_vote(key, socket.assigns.keys)
      {:noreply, assign(socket, voted_for: key)}
    end
  end

  @impl true
  def handle_info(%EhaPubsubMessages.PollResult{votes: votes}, socket) do
    results =
      Enum.map(socket.assigns.results, fn option ->
        %{option | votes: Map.get(votes, option.key, 0)}
      end)

    {:noreply, assign(socket, results: results, total_votes: calculate_total_votes(results))}
  end

  defp vote_allowed?(socket) do
    poll_id = {:legacy_poll_vote, socket.assigns.keys}
    RateLimiter.hit(poll_id, socket.assigns.client_ip, 1, @vote_window) == :ok
  end

  defp request_current_votes(keys) do
    PubSubContract.publish!(@pubsub, EhaPubsubMessages.PollRequest.new!(keys: keys))
  end

  defp cast_vote(key, keys) do
    PubSubContract.publish!(@pubsub, EhaPubsubMessages.PollVote.new!(key: key, keys: keys))
  end

  defp calculate_total_votes(results) do
    Enum.reduce(results, 0, fn opt, acc -> acc + opt.votes end)
  end

  # UI rendering stuff

  @impl true
  def render(assigns) do
    ~H"""
    <div class="my-6 p-6 rounded-2xl bg-white/[0.03] border border-white/10 backdrop-blur-sm">
      <div class="flex items-center gap-2 mb-4">
        <span class="text-lg">🗳️</span>
        <h3 class="text-lg font-bold bg-gradient-to-r from-[var(--theme-one)] to-[var(--theme-two)] bg-clip-text text-transparent">
          Quick Poll
        </h3>
      </div>

      <p class="text-sm text-white/70 mb-5">
        Which framework do you prefer?
      </p>

      <div class="flex flex-col gap-3">
        <.poll_option
          :for={{option, index} <- Enum.with_index(@results)}
          option={option}
          index={index}
          voted_for={@voted_for}
          total_votes={@total_votes}
        />
      </div>

      <div class="mt-4 text-xs text-white/50 text-center">
        {if @voted_for, do: "Thanks for voting!", else: "Click to vote"}
        <span class="mx-2">•</span>
        {@total_votes} {if @total_votes == 1, do: "vote", else: "votes"}
      </div>
    </div>
    """
  end

  @colors ["bg-[#21daa2]", "bg-[#36c3ef]"]

  defp poll_option(assigns) do
    percentage =
      if assigns.total_votes > 0 do
        round(assigns.option.votes / assigns.total_votes * 100)
      else
        0
      end

    is_selected = assigns.voted_for == assigns.option.key
    has_voted = assigns.voted_for != nil
    color = Enum.at(@colors, rem(assigns.index, length(@colors)))

    assigns =
      assigns
      |> assign(:percentage, percentage)
      |> assign(:is_selected, is_selected)
      |> assign(:has_voted, has_voted)
      |> assign(:color, color)

    ~H"""
    <button
      phx-click="vote"
      phx-value-key={@option.key}
      disabled={@has_voted}
      class={[
        "relative overflow-hidden rounded-xl p-4 text-left transition-all duration-300",
        "border bg-white/[0.02]",
        !@has_voted && "border-white/10 hover:border-white/30 hover:bg-white/[0.05] cursor-pointer",
        @has_voted && !@is_selected && "border-white/10 cursor-default",
        @is_selected && "border-[var(--theme-one)] cursor-default"
      ]}
    >
      <div
        class={["absolute inset-y-0 left-0 opacity-20", @color]}
        style={"width: #{@percentage}%; transition: width 0.5s ease-out;"}
      />

      <div class="relative flex items-center justify-between">
        <span class={[
          "font-medium",
          @is_selected && "text-[var(--theme-one)]",
          !@is_selected && "text-white/90"
        ]}>
          {if @is_selected, do: "✓ ", else: ""}{@option.name}
        </span>
        <span class="text-sm font-bold text-white/80">
          {@percentage}%
        </span>
      </div>

      <div class="relative mt-1 text-xs text-white/50">
        {@option.votes} {if @option.votes == 1, do: "vote", else: "votes"}
      </div>
    </button>
    """
  end
end
