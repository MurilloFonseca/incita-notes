defmodule IncitaNotesWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  use IncitaNotesWeb, :html

  # Embed all files in layouts/* within this module.
  # The default root.html.heex file contains the HTML
  # skeleton of your application, namely HTML headers
  # and other static content.
  embed_templates "layouts/*"


  attr :current_scope, :map, default: nil

  defp group_sidebar(assigns) do
    ~H"""
    <aside class="py-3 items-center flex flex-col w-[52px]">
      <div class="flex-1">
        <a href="/" class="flex-1 flex w-fit items-center gap-2">
          <img src={~p"/images/incita.svg"} width="40"/>
        </a>
      </div>

      <div :if={@current_scope} class="dropdown dropdown-right dropdown-end">
        <div
          tabindex="0"
          role="button"
          class="bg-gray-500 h-[36px] w-[36px] rounded-full flex justify-center items-center btn text-[#f1f1f1]"
        >
          {@current_scope.user.email |> String.first |> String.upcase}
        </div>

        <ul tabindex="-1" class="dropdown-content menu bg-base-100 rounded-box z-20 w-52 p-2 shadow-sm">
          <li>
            <.link href={~p"/users/settings"}>
              <.icon name="hero-adjustments-horizontal"/>Settings
            </.link>
          </li>
          <li>
            <.link href={~p"/users/log-out"} method="delete">
              <.icon name="hero-arrow-left-start-on-rectangle"/>Sign Out
            </.link>
          </li>
        </ul>
      </div>
    </aside>
    """
  end


  attr :current_scope, :map, default: nil

  slot :inner_block, required: true

  defp sheet_sidebar(assigns) do
    ~H"""
    <div class="drawer lg:drawer-open">
      <input id="sidebar" type="checkbox" class="drawer-toggle inline" phx-hook=".SidebarPersist">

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

      <div class="drawer-content">
        {render_slot(@inner_block)}
      </div>

      <div :if={@current_scope} class="drawer-side overflow-visible">
        <label for="sidebar" class="drawer-overlay"></label>
        <div class="flex min-h-full flex-col items-start is-drawer-close:w-0 is-drawer-open:w-74 bg-base-200">
          <ul class="menu w-full grow is-drawer-close:hidden">
            <li class="group">
              <div class="flex items-center justify-between">Teste</div>
            </li>

            <li>
              <span>Teste 2</span>
            </li>
          </ul>
        </div>
      </div>
    </div>
    """
  end


  attr :current_scope, :map, default: nil
  attr :sheet_title, :string, default: nil

  slot :sidebar_btn

  defp navbar(assigns) do
    ~H"""
    <nav class="navbar w-full pl-2 pr-4">
      <div class="flex flex-1 items-center">
        <label :if={@current_scope} for="sidebar" class="btn btn-square btn-ghost drawer-button">
          <.icon name="hero-bars-3"/>
        </label>

        <div :if={@sheet_title} class="px-4">{@sheet_title}</div>
      </div>
      <div class="flex-none">
        <ul class="flex flex-col px-1 space-x-4 items-center">
          <li><.theme_toggle/></li>
        </ul>
      </div>
    </nav>
    """
  end


  @doc """
  Renders your app layout.

  This function is typically invoked from every template,
  and it often contains your application menu, sidebar,
  or similar.

  ## Examples

      <Layouts.app flash={@flash}>
        <h1>Content</h1>
      </Layouts.app>

  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :sheet_title, :string, default: nil
  attr :current_scope, :map,
    default: nil,
    doc: "the current [scope](https://hexdocs.pm/phoenix/scopes.html)"

  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <.group_sidebar current_scope={@current_scope} />

    <.sheet_sidebar current_scope={@current_scope}>
      <.navbar current_scope={@current_scope} sheet_title={@sheet_title} />

      <main class="p-4 py-20 sm:px-6 lg:px-8">
        <div class="mx-auto max-w-2xl space-y-4">
          {render_slot(@inner_block)}
        </div>
      </main>
    </.sheet_sidebar>

    <.flash_group flash={@flash} />
    """
  end

  @doc """
  Shows the flash group with standard titles and content.

  ## Examples

      <.flash_group flash={@flash} />
  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :id, :string, default: "flash-group", doc: "the optional id of flash container"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title={gettext("We can't find the internet")}
        phx-disconnected={show(".phx-client-error #client-error") |> JS.remove_attribute("hidden")}
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title={gettext("Something went wrong!")}
        phx-disconnected={show(".phx-server-error #server-error") |> JS.remove_attribute("hidden")}
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end

  @doc """
  Provides dark vs light theme toggle based on themes defined in app.css.

  See <head> in root.html.heex which applies the theme before page load.
  """
  def theme_toggle(assigns) do
    ~H"""
    <div class="card relative flex flex-row items-center border-2 border-base-300 bg-base-300 rounded-full">
      <div class="absolute w-1/3 h-full rounded-full border-1 border-base-200 bg-base-100 brightness-200 left-0 [[data-theme=light]_&]:left-1/3 [[data-theme=dark]_&]:left-2/3 transition-[left]" />

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="system"
      >
        <.icon name="hero-computer-desktop-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="light"
      >
        <.icon name="hero-sun-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="dark"
      >
        <.icon name="hero-moon-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>
    </div>
    """
  end
end
