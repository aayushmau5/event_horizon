defmodule EventHorizon.Chat do
  @moduledoc """
  Shared chat topics and the single path for posting a chat entry:
  store it in `EventHorizon.ChatBuffer`, then broadcast it to every
  chat subscriber.
  """

  alias EventHorizon.ChatBuffer

  @pubsub EventHorizon.PubSub
  @admin_topic "chat:admin"

  def topic, do: EventHorizon.Pulse.chat_topic()

  @doc """
  Presence topic that holds me(admin) while signed in to the chat.
  """
  def admin_topic, do: @admin_topic

  def new_id, do: System.unique_integer([:monotonic, :positive])

  def publish(message) do
    try do
      ChatBuffer.push(message)
    catch
      :exit, _ -> :ok
    end

    Phoenix.PubSub.broadcast(@pubsub, topic(), {:chat_message, message})
  end

  def kind(message), do: Map.get(message, :kind, :message)
end
