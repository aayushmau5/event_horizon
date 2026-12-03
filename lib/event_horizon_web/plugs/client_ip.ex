defmodule EventHorizonWeb.Plugs.ClientIP do
  @moduledoc """
  Stores the visitor's IP in the session so LiveViews can read it on mount.
  """

  import Plug.Conn

  alias EventHorizon.ClientIP

  def init(opts), do: opts

  def call(conn, _opts) do
    ip = ClientIP.from_conn(conn)

    if get_session(conn, ClientIP.session_key()) == ip do
      conn
    else
      put_session(conn, ClientIP.session_key(), ip)
    end
  end
end
