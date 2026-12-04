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
  attr :sheet_title, :string, default: nil

  defp navbar(assigns) do
    ~H"""
    <nav class="navbar w-full pl-2 pr-4 min-h-2 bg-base-200">
      <div class="flex flex-1 items-center">
        <label :if={@current_scope} for="sidebar" class="btn btn-square btn-ghost drawer-button">
          <.icon name="hero-bars-3" />
        </label>
        <input
          :if={@sheet_title}
          type="text"
          class="
            field-sizing-content rounded-lg px-2 py-0.25 hover:bg-[#323334] active:bg-neutral
            cursor-text border border-transparent focus:border-info focus:outline-none 
          "
          value={@sheet_title}
          onfocus="this.select()"
        >
      </div>

      <div class="flex-none">
        <ul class="flex flex-col px-1 space-x-4 items-center">
          <li><.theme_toggle /></li>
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
  attr :socket, :any, required: true

  attr :current_scope, :map,
    default: nil,
    doc: "the current [scope](https://hexdocs.pm/phoenix/scopes.html)"

  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <aside class="py-3 items-center flex flex-col w-[52px] gap-7 min-h-full bg-base-200">
      {live_render(@socket, IncitaNotesWeb.GroupLayoutLive,
        id: "group-sidebar",
        session: %{"current_scope" => @current_scope},
        sticky: true
      )}
    </aside>

    <div class="drawer lg:drawer-open w-full min-w-0 min-h-0">
      {live_render(@socket, IncitaNotesWeb.SheetLayoutLive,
        id: "sheet-sidebar",
        session: %{"current_scope" => @current_scope},
        sticky: true
      )}


      <div class="drawer-content bg-base-200 min-w-0 min-h-0">
        <%!-- Navbar --%>
        <.navbar current_scope={@current_scope} sheet_title={@sheet_title} />

        <div class="divider m-0 h-auto"></div>

        <%!-- Main --%>
        <main class="p-4 py-20 sm:px-6 lg:px-8">
          <div class="mx-auto max-w-2xl space-y-4">{render_slot(@inner_block)}</div>
        </main>
      </div>
    </div>

    <%!-- Flash group --%>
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
      <.flash kind={:info} flash={@flash} /> <.flash kind={:error} flash={@flash} />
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
