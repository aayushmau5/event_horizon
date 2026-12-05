defmodule EventHorizonWeb.LiveViewSocket do
  @moduledoc """
  The LiveView socket, extended with the pulse channels so the footer and
  post stats share the page's existing websocket.
  """

  use Phoenix.LiveView.Socket

  alias EventHorizon.ClientIP

  @registry EventHorizon.SocketRegistry
  @max_sockets_per_ip 70

  channel "pulse", EventHorizonWeb.PulseChannel
  channel "pulse:blog:*", EventHorizonWeb.PulseChannel

  def connect(_params, socket, connect_info) do
    session = connect_info[:session] || %{}
    ip = ClientIP.from_session(session)

    if admit?(ip) do
      {:ok, assign(socket, client_ip: ip, user_agent: connect_info[:user_agent])}
    else
      :error
    end
  end

  defp admit?(ip) do
    {:ok, _owner} = Registry.register(@registry, ip, nil)

    if Registry.count_match(@registry, ip, :_) <= @max_sockets_per_ip do
      true
    else
      Registry.unregister(@registry, ip)
      false
    end
  end
end
