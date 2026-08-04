defmodule IncitaNotesWeb.PageController do
  use IncitaNotesWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
