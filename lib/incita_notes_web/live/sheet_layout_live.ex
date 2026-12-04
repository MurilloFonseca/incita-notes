defmodule IncitaNotesWeb.SheetLayoutLive do
  use IncitaNotesWeb, :live_view

  @impl true
  def mount(_params, session, socket) do
    current_scope = session["current_scope"]

    if connected?(socket) && current_scope do
      Phoenix.PubSub.subscribe(
        IncitaNotes.PubSub,
        "user:#{current_scope.user.id}:selected_group"
      )
    end

    socket =
      socket
      |> assign(search_doc: true)
      |> assign(current_scope: current_scope)
      |> assign(selected_group: nil)
      |> assign(group_admin?: false)

    {:ok, socket, layout: false}
  end

  @impl true
  def handle_event("search:change", _params, %{assigns: %{search_doc: doc}} = socket) do
    {:noreply, assign(socket, search_doc: !doc)}
  end

  @impl true
  def handle_info({:selected_group_changed, {group, admin?}}, %{assigns: %{selected_group: selected_group}} = socket) do
    if selected_group && selected_group.id == group.id do
      {:noreply, socket}
    else
      {:noreply,
       socket
       |> assign(selected_group: group)
       |> assign(group_admin?: admin?)}
    end
  end

  defp folders() do
    [
      %{
        id: "1",
        name: "Pasta 1",
        sheets: [
          %{
            id: "1",
            name: "Página 11"
          },
          %{
            id: "2",
            name: "Página 12"
          }
        ]
      },
      %{
        id: "2",
        name: "Pasta 2",
        sheets: [
          %{
            id: "1",
            name: "Página 21"
          },
          %{
            id: "2",
            name: "Página 22"
          }
        ]
      }
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="drawer lg:drawer-open h-dvh overflow-hidden">
      <input
        id="sidebar"
        type="checkbox"
        class="drawer-toggle inline"
        phx-hook=".SidebarPersist"
        phx-update="ignore"
      />
      <script>
        (() => {
          const state = localStorage.getItem('sidebar:state');

          if (state !== null) {
            document.getElementById('sidebar').checked = state === 'true';
          }
        })();
      </script>

      <script :type={Phoenix.LiveView.ColocatedHook} name=".SidebarPersist">
        export default {
          mounted() {
            const state = localStorage.getItem("sidebar:state");

            if (state !== null) this.el.checked = state === "true";

            this.el.addEventListener("change", () => {
              localStorage.setItem("sidebar:state", this.el.checked);
            });
          }
        }
      </script>

      <div :if={@current_scope} class="drawer-side z-30 lg:z-0 !h-dvh overflow-hidden">
        <label for="sidebar" class="drawer-overlay"></label>

        <div class="flex h-full min-h-0 flex-col items-start is-drawer-close:w-0 is-drawer-open:w-74 bg-base-300 overflow-hidden">

          <div class="flex min-h-[51.2px] w-full shrink-0 items-center px-2 is-drawer-close:hidden">
            <div :if={@selected_group} class="dropdown">
              <div
                tabindex="0"
                role="button"
                class="rounded-lg pl-2 pr-1 py-0.25 hover:bg-[#323334] active:bg-neutral cursor-pointer"
              >
                {@selected_group.name}
                <.icon name="hero-chevron-down"/>
              </div>

              <ul tabindex="-1" class="dropdown-content menu bg-base-100 rounded-box w-48 p-2 shadow-sm">
                <li>
                  <.link navigate={~p"/teste"}>
                    <.icon name="hero-arrow-right-start-on-rectangle" />Leave
                  </.link>
                </li>
                <li>
                  <.link navigate={~p"/teste"}>
                    <.icon name="hero-user" />Members
                  </.link>
                </li>

                <%= if @group_admin? do %>
                  <li>
                    <.link navigate={~p"/groups/#{@selected_group.id}/edit"}>
                      <.icon name="hero-pencil-square" />Edit
                    </.link>
                  </li>
                  <li>
                    <.link navigate={~p"/teste"}>
                      <.icon name="hero-trash" />Delete
                    </.link>
                  </li>
                <% end %>
              </ul>

            </div>
          </div>

          <div class="divider m-0 h-auto"></div>

          <div class="is-drawer-close:hidden flex items-center gap-2 min-h-8 w-full shrink-0 p-2">
            <label class="input input-xs">
              <.icon name="hero-magnifying-glass" class="h-4 w-4"/>

              <input type="search" placeholder="Search" class="pb-0.5">

              <div class="btn btn-square btn-ghost btn-xs" phx-click="search:change">
                <%= if @search_doc do %>
                  <.icon name="hero-document" class="size-3"/>
                <% else %>
                  <.icon name="hero-folder" class="size-3"/>
                <% end %>
              </div>

            </label>

            <div class="btn btn-square btn-ghost">
              <.icon name="hero-folder-plus" />
            </div>
          </div>

          <ul class="menu flex-nowrap w-full flex-1 min-h-0 overflow-y-auto scrollbar-none overscroll-contain is-drawer-close:hidden" phx-update="ignore" id="sheets-menu">
            <li :for={folder <- folders()} id={"folder:#{folder.id}"}>
              <details>
                <summary>
                  {folder.name}

                  <button class="btn btn-square btn-ghost btn-xs">
                    <.icon name="hero-plus"/>
                  </button>
                </summary>

                <ul>
                  <li :for={sheet <- folder.sheets} class="group">
                    <div class="page-row flex items-center justify-between w-full">
                      <span>{sheet.name}</span>

                      <button
                        popovertarget={"sheet-#{folder.id}:#{sheet.id}-options"}
                        style={"anchor-name: --sheet-#{folder.id}:#{sheet.id}-anchor"}
                        class="
                          btn btn-square btn-ghost btn-xs opacity-0 group-hover:opacity-100
                          transition-opacity duration-150 options-button
                        "
                      >
                        <.icon name="hero-ellipsis-horizontal" class="size-5"/>
                      </button>

                      <ul
                        popover="auto"
                        id={"sheet-#{folder.id}:#{sheet.id}-options"}
                        style={
                          "position-anchor: --sheet-#{folder.id}:#{sheet.id}-anchor;
                           position-area: block-end span-inline-end;"
                        }
                        class="page-options dropdown menu bg-base-100 rounded-box w-52 p-2 shadow-sm"
                      >
                        <li>
                          <.link navigate={~p"/teste"}>
                            <.icon name="hero-pencil-square" />Edit
                          </.link>
                        </li>
                        <li>
                          <.link navigate={~p"/teste"}>
                            <.icon name="hero-trash" />Delete
                          </.link>
                        </li>
                      </ul>
                    </div>
                  </li>

                </ul>
              </details>
            </li>
          </ul>

        </div>
      </div>
    </div>
    """
  end
end
