defmodule TymeslotWeb.RootRedirectController do
  @moduledoc "Serves the public homepage or opens the signed-in host's dashboard."
  use TymeslotWeb, :controller

  def privacy(conn, _params) do
    conn |> put_root_layout(false) |> put_layout(false) |> render(:privacy)
  end

  @spec index(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def index(conn, _params) do
    if conn.assigns[:current_user] do
      redirect(conn, to: ~p"/dashboard")
    else
      conn
      |> put_root_layout(false)
      |> put_layout(false)
      |> render(:home)
    end
  end
end
