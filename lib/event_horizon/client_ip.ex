defmodule EventHorizon.ClientIP do
  @moduledoc """
  Resolves the visitor's IP address.

  On Fly.io the proxy sets `fly-client-ip` to the address that connected to
  its edge. `x-forwarded-for` is not used because its first entry is
  client-controlled. LiveViews read the address from the session, where
  `EventHorizonWeb.Plugs.ClientIP` stores it during the HTTP request.
  """

  @session_key "client_ip"

  def session_key, do: @session_key

  @doc """
  Extracts the client IP from a `Plug.Conn`.
  """
  def from_conn(conn) do
    with true <- trust_fly_header?(),
         [header | _] <- Plug.Conn.get_req_header(conn, "fly-client-ip"),
         {:ok, address} <- :inet.parse_address(String.to_charlist(String.trim(header))) do
      address |> :inet.ntoa() |> to_string()
    else
      _ -> conn.remote_ip |> :inet.ntoa() |> to_string()
    end
  end

  @doc """
  Reads the client IP stored in a LiveView session.
  """
  def from_session(session) do
    Map.get(session, @session_key, "unknown")
  end

  defp trust_fly_header? do
    Application.get_env(:event_horizon, :trust_fly_client_ip, false)
  end
end
