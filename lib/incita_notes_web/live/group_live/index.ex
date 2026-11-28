defmodule IncitaNotesWeb.GroupLive.Index do
  use IncitaNotesWeb, :live_view

  alias IncitaNotes.Groups

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope} socket={@socket}>
      <.header>
        Listing Groups
        <:actions>
          <.button variant="primary" navigate={~p"/groups/new"}>
            <.icon name="hero-plus" /> New Group
          </.button>
        </:actions>
      </.header>

      <.table
        id="groups"
        rows={@streams.groups}
        row_click={fn {_id, group} -> JS.navigate(~p"/groups/#{group}") end}
      >
        <:col :let={{_id, group}} label="Name">{group.name}</:col>
        <:action :let={{_id, group}}>
          <div class="sr-only">
            <.link navigate={~p"/groups/#{group}"}>Show</.link>
          </div>
          <.link navigate={~p"/groups/#{group}/edit"}>Edit</.link>
        </:action>
        <:action :let={{id, group}}>
          <.link
            phx-click={JS.push("delete", value: %{id: group.id}) |> hide("##{id}")}
            data-confirm="Are you sure?"
          >
            Delete
          </.link>
        </:action>
      </.table>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Groups.subscribe_groups(socket.assigns.current_scope)
    end

    {:ok,
     socket
     |> assign(:page_title, "Listing Groups")
     |> stream(:groups, list_groups(socket.assigns.current_scope))}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    group = Groups.get_group!(socket.assigns.current_scope, id)
    {:ok, _} = Groups.delete_group(socket.assigns.current_scope, group)

    {:noreply, stream_delete(socket, :groups, group)}
  end

  @impl true
  def handle_info({type, %IncitaNotes.Groups.Group{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply, stream(socket, :groups, list_groups(socket.assigns.current_scope), reset: true)}
  end

  defp list_groups(current_scope) do
    Groups.list_user_groups(current_scope)
  end
end
