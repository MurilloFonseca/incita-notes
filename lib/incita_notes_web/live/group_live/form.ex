defmodule IncitaNotesWeb.GroupLive.Form do
  use IncitaNotesWeb, :live_view

  alias IncitaNotes.Groups
  alias IncitaNotes.Groups.Group

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope} socket={@socket}>
      <.header>
        {@page_title}
        <:subtitle>Create a new group</:subtitle>
      </.header>

      <.form for={@form} id="group-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:name]} type="text" label="Name" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Group</.button>
        </footer>
      </.form>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    {:ok,
     socket
     |> apply_action(socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    group = Groups.get_group!(socket.assigns.current_scope, id)

    socket
    |> assign(:page_title, "Edit Group")
    |> assign(:group, group)
    |> assign(:form, to_form(Groups.change_group(socket.assigns.current_scope, group)))
  end

  defp apply_action(socket, :new, _params) do
    group = %Group{user_id: socket.assigns.current_scope.user.id}

    socket
    |> assign(:page_title, "New Group")
    |> assign(:group, group)
    |> assign(:form, to_form(Groups.change_group(socket.assigns.current_scope, group)))
  end

  @impl true
  def handle_event("validate", %{"group" => group_params}, socket) do
    changeset =
      Groups.change_group(socket.assigns.current_scope, socket.assigns.group, group_params)

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"group" => group_params}, socket) do
    save_group(socket, socket.assigns.live_action, group_params)
  end

  defp save_group(socket, :edit, group_params) do
    case Groups.update_group(socket.assigns.current_scope, socket.assigns.group, group_params) do
      {:ok, group} ->
        {:noreply,
         socket
         |> put_flash(:info, "Group updated successfully")
         |> push_navigate(to: ~p"/groups/#{group}")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_group(socket, :new, group_params) do
    case Groups.create_group(socket.assigns.current_scope, group_params) do
      {:ok, group} ->
        {:noreply,
         socket
         |> put_flash(:info, "Group created successfully")
         |> push_navigate(to: ~p"/groups/#{group}")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end
end
