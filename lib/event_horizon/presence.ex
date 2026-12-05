defmodule EventHorizon.Presence do
  @moduledoc """
  Tracks real-time presence for site and blog visitors.

  Uses Phoenix.Presence with PG2 adapter for cluster-wide presence tracking.
  Presence is tracked by user IP to deduplicate multiple tabs from the same user.
  `EventHorizon.Pulse` sends the throttled counts to the Accumulator.
  """

  use Phoenix.Presence,
    otp_app: :event_horizon,
    pubsub_server: EventHorizon.PubSub
end
