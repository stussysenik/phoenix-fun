defmodule PhoenixFunWeb.ParticleConstellationLive do
  use PhoenixFunWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Particle Constellation")}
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
      <h1 class="text-3xl font-bold mb-2">Particle Constellation</h1>
      <p class="text-base-content/60 mb-6">Move your mouse to attract particles. Connections form when particles are near each other.</p>

      <div class="card bg-base-200 p-4">
        <div id="particle-constellation" phx-hook="ParticleConstellation" class="w-full cursor-crosshair">
          <svg viewBox="0 0 800 600" class="w-full rounded-lg bg-base-300">
            <rect width="800" height="600" fill="oklch(0.12 0.02 250)" />
          </svg>
        </div>
      </div>

      <div class="mt-4 flex gap-2">
        <span class="badge badge-success badge-outline">Zero Server Cost</span>
        <span class="badge badge-ghost">Canvas-free SVG Particles</span>
      </div>
    </div>
    """
  end
end
