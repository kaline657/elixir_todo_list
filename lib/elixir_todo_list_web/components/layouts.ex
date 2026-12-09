
defmodule ElixirTodoListWeb.Layouts do
  @moduledoc """
  Layout principal da aplicacao Todo List.
  """

  use ElixirTodoListWeb, :html

  embed_templates "layouts/*"

  attr :flash, :map, required: true
  attr :current_scope, :map, default: nil
  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <div class="min-h-screen bg-slate-50 text-slate-900">
      <header class="border-b border-slate-200 bg-white">
        <div class="mx-auto max-w-5xl px-5 py-5 flex items-center justify-between">
          <a href="/" class="flex items-center gap-3 no-underline">
            <div class="flex size-11 items-center justify-center rounded-2xl bg-indigo-600 text-white shadow-sm">
              <.icon name="hero-check-circle" class="size-7" />
            </div>

            <div>
              <p class="text-lg font-bold tracking-tight text-slate-900">
                Todo List
              </p>
              <p class="text-xs text-slate-500">
                Organize seu dia
              </p>
            </div>
          </a>

          <span class="hidden sm:inline-flex rounded-full border border-indigo-100 bg-indigo-50 px-4 py-2 text-xs font-semibold text-indigo-700">
            Elixir + LiveView
          </span>
        </div>
      </header>

      <main class="mx-auto max-w-5xl px-4 py-8 sm:px-8 sm:py-12">
        {render_slot(@inner_block)}
      </main>

      <.flash_group flash={@flash} />
    </div>
    """
  end

  attr :flash, :map, required: true
  attr :id, :string, default: "flash-group"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title={gettext("We can't find the internet")}
        phx-disconnected={
          show(".phx-client-error #client-error")
          |> JS.remove_attribute("hidden", to: ".phx-client-error #client-error")
        }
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
        phx-disconnected={
          show(".phx-server-error #server-error")
          |> JS.remove_attribute("hidden", to: ".phx-server-error #server-error")
        }
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end
end
