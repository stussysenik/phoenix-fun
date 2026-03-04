defmodule PhoenixFunWeb.FlowFieldLive do
  use PhoenixFunWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Flow Field")}
  end

  @impl true
  def handle_info(%{event: "presence_diff"}, socket) do
    count = PhoenixFun.Presence.list("viewers") |> map_size()
    {:noreply, assign(socket, :viewer_count, count)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="max-w-4xl mx-auto">
      <h1 class="text-3xl font-bold mb-2">Generative Flow Field</h1>
      <p class="text-base-content/60 mb-6">Simplex noise generates a vector field. Particles follow the flow, creating organic trails.</p>

      <div class="card bg-base-200 p-4">
        <div id="flow-field" phx-hook="FlowField" class="w-full">
          <svg viewBox="0 0 800 600" class="w-full rounded-lg bg-base-300">
            <rect width="800" height="600" fill="oklch(0.1 0.01 40)" />
          </svg>
        </div>

        <div class="flex justify-center gap-3 mt-4">
          <button phx-click="reset-field" class="btn btn-sm btn-outline">Reset</button>
          <button phx-click="change-palette" class="btn btn-sm btn-outline">Change Palette</button>
        </div>
      </div>

      <div class="mt-4 flex gap-2">
        <span class="badge badge-info badge-outline">Client-Side</span>
        <span class="badge badge-ghost">Simplex Noise + SVG Paths</span>
      </div>
    </div>
    """
  end

  @impl true
  def handle_event("reset-field", _params, socket) do
    {:noreply, push_event(socket, "reset", %{})}
  end

  @impl true
  def handle_event("change-palette", _params, socket) do
    {:noreply, push_event(socket, "change-palette", %{})}
  end
end
