defmodule EventHorizon.ChatBuffer do
  @moduledoc """
  In-memory ring buffer for recent chat messages.
  New connections receive the last N messages on mount.

  Ambient lines are kept apart from visitor messages, so they never
  push real chat out of the buffer.
  """

  use Agent

  alias EventHorizon.Chat

  @max_messages 50
  @max_ambient 10

  def start_link(_opts) do
    Agent.start_link(fn -> %{messages: [], ambient: []} end, name: __MODULE__)
  end

  def push(message) do
    {key, limit} =
      if Chat.kind(message) == :ambient,
        do: {:ambient, @max_ambient},
        else: {:messages, @max_messages}

    Agent.update(__MODULE__, fn state ->
      Map.update!(state, key, &Enum.take([message | &1], limit))
    end)
  end

  def recent do
    Agent.get(__MODULE__, fn %{messages: messages, ambient: ambient} ->
      Enum.sort_by(messages ++ ambient, & &1.id)
    end)
  end
end
