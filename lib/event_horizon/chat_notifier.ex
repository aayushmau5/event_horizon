defmodule EventHorizon.ChatNotifier do
  @moduledoc """
  Pushes visitor chat messages to my phone through ntfy while i am
  not signed in to the chat.

  The first message goes out at once. Messages that arrive in the next
  `@window` are batched into one push. The process does not start unless
  `NTFY_TOPIC` is set.
  """

  use GenServer

  require Logger

  alias EventHorizon.Chat
  alias EventHorizon.Presence

  @window :timer.seconds(30)
  @notify_kinds [:message, :action]
  @preview_lines 5

  def start_link(opts) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  def enabled? do
    topic = Application.get_env(:event_horizon, :ntfy, [])[:topic]
    is_binary(topic) and topic != ""
  end

  @impl true
  def init(_opts) do
    if enabled?() do
      Phoenix.PubSub.subscribe(EventHorizon.PubSub, Chat.topic())
      {:ok, %{pending: [], timer: nil}}
    else
      :ignore
    end
  end

  @impl true
  def handle_info({:chat_message, message}, state) do
    if notify?(message) do
      {:noreply, queue(state, message)}
    else
      {:noreply, state}
    end
  end

  def handle_info(:flush, %{pending: []} = state) do
    {:noreply, %{state | timer: nil}}
  end

  def handle_info(:flush, state) do
    if admin_away?(), do: push(Enum.reverse(state.pending))
    {:noreply, %{state | pending: [], timer: start_window()}}
  end

  def handle_info(_message, state), do: {:noreply, state}

  defp notify?(message) do
    Chat.kind(message) in @notify_kinds and !message.admin and admin_away?()
  end

  defp admin_away?, do: Presence.list(Chat.admin_topic()) == %{}

  defp queue(%{timer: nil} = state, message) do
    push([message])
    %{state | timer: start_window()}
  end

  defp queue(state, message), do: %{state | pending: [message | state.pending]}

  defp start_window, do: Process.send_after(self(), :flush, @window)

  defp push(messages) do
    title = title(length(messages))
    body = body(messages)

    Task.Supervisor.start_child(EventHorizon.TaskSupervisor, fn -> send_push(title, body) end)
  end

  defp send_push(title, body) do
    config = Application.get_env(:event_horizon, :ntfy, [])
    url = String.trim_trailing(config[:url] || "https://ntfy.sh", "/") <> "/" <> config[:topic]

    result =
      Req.post(url,
        body: body,
        headers: [
          {"title", title},
          {"tags", "speech_balloon"},
          {"click", EventHorizonWeb.Endpoint.url()}
        ],
        retry: false,
        receive_timeout: 5_000
      )

    case result do
      {:ok, %Req.Response{status: status}} when status in 200..299 ->
        :ok

      {:ok, %Req.Response{status: status}} ->
        Logger.warning("ntfy push failed with status #{status}")

      {:error, error} ->
        Logger.warning("ntfy push failed: #{Exception.message(error)}")
    end
  end

  defp title(1), do: "New chat message"
  defp title(count), do: "#{count} new chat messages"

  defp body(messages) do
    shown = Enum.take(messages, -@preview_lines)
    hidden = length(messages) - length(shown)
    lines = Enum.map(shown, &line/1)

    lines = if hidden > 0, do: ["...#{hidden} earlier" | lines], else: lines
    Enum.join(lines, "\n")
  end

  defp line(%{kind: :action} = message), do: "* #{message.username} #{message.text}"
  defp line(message), do: "#{message.username}: #{message.text}"
end
