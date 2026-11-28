defmodule IncitaNotesWeb.GroupLive.Show do
  use IncitaNotesWeb, :live_view

  alias IncitaNotes.Groups

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope} socket={@socket}>
      <.header>
        Group {@group.id}
        <:subtitle>This is a group record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/groups"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/groups/#{@group}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit group
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Name">{@group.name}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    if connected?(socket) do
      Groups.subscribe_groups(socket.assigns.current_scope)
    end

    {:ok,
     socket
     |> assign(:page_title, "Show Group")
     |> assign(:group, Groups.get_group!(socket.assigns.current_scope, id))}
  end

  @impl true
  def handle_info(
        {:updated, %IncitaNotes.Groups.Group{id: id} = group},
        %{assigns: %{group: %{id: id}}} = socket
      ) do
    {:noreply, assign(socket, :group, group)}
  end

  def handle_info(
        {:deleted, %IncitaNotes.Groups.Group{id: id}},
        %{assigns: %{group: %{id: id}}} = socket
      ) do
    {:noreply,
     socket
     |> put_flash(:error, "The current group was deleted.")
     |> push_navigate(to: ~p"/groups")}
  end

  def handle_info({type, %IncitaNotes.Groups.Group{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply, socket}
  end
end
