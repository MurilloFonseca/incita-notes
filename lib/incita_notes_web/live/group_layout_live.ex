defmodule IncitaNotesWeb.GroupLayoutLive do
  use IncitaNotesWeb, :live_view

  alias IncitaNotes.Groups

  @per_page 8

  @impl true
  def mount(_params, session, socket) do
    current_scope = session["current_scope"]

    socket =
      socket
      |> assign(selected_group_id: nil)
      |> assign(current_scope: current_scope)
      |> assign(page: 0, has_more_pages?: false)
      |> stream(:groups, [])

    socket =
      if current_scope do
        Phoenix.PubSub.subscribe(IncitaNotes.PubSub, "user:#{current_scope.user.id}:groups")

        load_groups(socket)
      else
        socket
      end

    {:ok, socket, layout: false}
  end

  defp load_groups(%{assigns: %{page: page, current_scope: scope}} = socket) do
    offset = page * @per_page

    groups = Groups.list_user_groups_paginate(scope, @per_page + 1, offset)

    has_more_pages = length(groups) > @per_page
    current_page_groups = Enum.take(groups, @per_page)

    socket
    |> assign(has_more_pages?: has_more_pages)
    |> stream(:groups, current_page_groups, reset: true)
  end

  @impl true
  def handle_event("groups:prev-page", _params, %{assigns: %{page: page}} = socket) do
    prev_page = max(0, page - 1)

    {:noreply,
     socket
     |> assign(page: prev_page)
     |> load_groups()}
  end

  @impl true
  def handle_event("groups:next-page", _params, %{assigns: %{page: page}} = socket) do
    next_page = page + 1

    {:noreply,
     socket
     |> assign(page: next_page)
     |> load_groups()}
  end

  @impl true
  def handle_event("groups:select", %{"id" => group_id}, socket) do
    select_group(socket, group_id)
  end

  @impl true
  def handle_event("groups:restore", %{"id" => group_id}, socket) do
    select_group(socket, group_id)
  end

  defp select_group(socket, group_id) do
    scope = socket.assigns.current_scope

    case Groups.get_group_and_admin!(scope, group_id) do
      %{group: nil} ->
        {:noreply, socket}

      %{group: group, admin: admin?} ->
        if socket.assigns[:selected_group_id] != group.id do
          Phoenix.PubSub.broadcast(
            IncitaNotes.PubSub,
            "user:#{scope.user.id}:selected_group",
            {:selected_group_changed, {group, admin?}}
          )
        end

        {:noreply,
         socket
         |> assign(selected_group: group)
         |> assign(selected_group_id: group.id)
         |> load_groups()
         |> push_event("selected-group-changed", %{id: group.id})}
    end
  end

  @impl true
  def handle_info(_message, socket) do
    {:noreply, socket |> load_groups()}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="flex-1">
      <div id="group-selection-storage" phx-hook=".GroupSelectionStorage"></div>

      <script :type={Phoenix.LiveView.ColocatedHook} name=".GroupSelectionStorage">
        export default {
          mounted() {
            // Restore the previously selected group.
            const groupId = localStorage.getItem("group:selected");

            if (groupId) {
              this.pushEvent("groups:restore", { id: groupId });
            }

            // Persist subsequent selections.
            this.handleEvent("selected-group-changed", ({ id }) => {
              if (id) {
                localStorage.setItem("group:selected", id);
              } else {
                localStorage.removeItem("group:selected");
              }
            });
          }
        }
      </script>

      <a href="/" class="flex-1 flex w-fit items-center gap-2">
        <img src={~p"/images/incita.svg"} width="40" />
      </a>

      <div class="flex flex-col items-center mt-10 gap-3">
        <button
          phx-click="groups:prev-page"
          class={[
            "cursor-pointer",
            if(!@current_scope || @page <= 0, do: "invisible")
          ]}
        >
          <.icon name="hero-chevron-up" class="w-4 h-4" />
        </button>

        <div
          :if={@current_scope}
          id="groups"
          phx-update="stream"
          class="
            flex flex-col items-center gap-4
          "
        >
          <div
            :for={{id, group} <- @streams.groups}
            id={id}
            class="tooltip tooltip-right z-20"
            data-tip={group.name}
          >
            <.link
              phx-click="groups:select"
              phx-value-id={group.id}
              class={[
                "bg-primary h-[36px] w-[36px] rounded-full flex justify-center items-center btn text-[#f1f1f1]",
                if(group.id == @selected_group_id, do: "border-2 border-accent h-[40px] w-[40px]")
              ]}
            >
              {first_letter(group.name)}
            </.link>
          </div>
        </div>

        <button
          :if={@has_more_pages?}
          phx-click="groups:next-page"
          class="cursor-pointer"
        >
          <.icon name="hero-chevron-down" class="h-4 w-4" />
        </button>
      </div>
    </div>

    <.link
      :if={@current_scope}
      navigate={~p"/groups/new"}
      class="tooltip tooltip-right z-20 btn btn-ghost btn-square"
      data-tip="New group"
    >
      <.icon name="hero-plus-circle" class="w-7 h-7" />
    </.link>

    <div :if={@current_scope} class="dropdown dropdown-right dropdown-end">
      <div
        tabindex="0"
        role="button"
        class="bg-gray-500 h-[36px] w-[36px] rounded-full flex justify-center items-center btn text-[#f1f1f1]"
      >
        {first_letter(@current_scope.user.email)}
      </div>

      <ul
        tabindex="-1"
        class="dropdown-content menu bg-base-100 rounded-box z-20 w-52 p-2 shadow-sm"
      >
        <li>
          <.link navigate={~p"/users/settings"}>
            <.icon name="hero-adjustments-horizontal" />Settings
          </.link>
        </li>

        <li>
          <.link href={~p"/users/log-out"} method="delete">
            <.icon name="hero-arrow-left-start-on-rectangle" />Sign Out
          </.link>
        </li>
      </ul>
    </div>
    """
  end

  defp first_letter(str) do
    str |> String.first() |> String.upcase()
  end
end
