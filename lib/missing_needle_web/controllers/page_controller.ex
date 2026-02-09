defmodule MissingNeedleWeb.PageController do
  use MissingNeedleWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
