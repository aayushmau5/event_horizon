defmodule EventHorizonWeb.LiveViewSocket do
  @moduledoc """
  The LiveView socket, extended with the pulse channels so the footer and
  post stats share the page's existing websocket.
  """

  use Phoenix.LiveView.Socket

  alias EventHorizon.ClientIP

  channel "pulse", EventHorizonWeb.PulseChannel
  channel "pulse:blog:*", EventHorizonWeb.PulseChannel

  def connect(_params, socket, connect_info) do
    session = connect_info[:session] || %{}

    {:ok,
     assign(socket,
       client_ip: ClientIP.from_session(session),
       user_agent: connect_info[:user_agent]
     )}
  end
end
