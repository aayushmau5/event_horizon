defmodule EventHorizonWeb.ThemesController do
  use EventHorizonWeb, :controller

  alias EventHorizonWeb.Themes

  def index(conn, _params) do
    conn
    |> put_resp_header("cache-control", "public, max-age=31536000, immutable")
    |> json(Themes.themes_with_variables())
  end
end
