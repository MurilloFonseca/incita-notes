defmodule IncitaNotesWeb.TesteLive do
  use IncitaNotesWeb, :live_view

  @impl true
  def mount(_, _, s) do
    {:ok, s}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app socket={@socket} flash={@flash} sheet_title="teste" current_scope={@current_scope}>
      <div class="flex bg-base-100 w-full h-120 justify-center">
        <textarea class="w-full"/>
      </div>
    </Layouts.app>
    """
  end
end
