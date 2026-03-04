defmodule PhoenixFunWeb.MorphGalleryLive do
  use PhoenixFunWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "SVG Morphing")}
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
      <h1 class="text-3xl font-bold mb-2">SVG Morphing Gallery</h1>
      <p class="text-base-content/60 mb-6">Click shapes to morph between them using Flubber path interpolation.</p>

      <div class="card bg-base-200 p-4">
        <div id="morph-gallery" phx-hook="MorphGallery" class="w-full">
          <svg viewBox="0 0 800 600" class="w-full rounded-lg bg-base-300">
            <defs>
              <filter id="morph-glow">
                <feGaussianBlur stdDeviation="4" result="blur" />
                <feMerge>
                  <feMergeNode in="blur" />
                  <feMergeNode in="SourceGraphic" />
                </feMerge>
              </filter>
            </defs>
            <rect width="800" height="600" fill="oklch(0.15 0.02 270)" />
            <g transform="translate(400,300)" filter="url(#morph-glow)">
              <path id="morph-path" fill="oklch(0.7 0.2 280)" opacity="0.8" />
            </g>
          </svg>
        </div>

        <div class="flex justify-center gap-3 mt-4">
          <button phx-click="morph" phx-value-shape="circle" class="btn btn-sm btn-outline">Circle</button>
          <button phx-click="morph" phx-value-shape="star" class="btn btn-sm btn-outline">Star</button>
          <button phx-click="morph" phx-value-shape="heart" class="btn btn-sm btn-outline">Heart</button>
          <button phx-click="morph" phx-value-shape="hexagon" class="btn btn-sm btn-outline">Hexagon</button>
          <button phx-click="morph" phx-value-shape="spiral" class="btn btn-sm btn-outline">Spiral</button>
        </div>
      </div>

      <div class="mt-4 flex gap-2">
        <span class="badge badge-info badge-outline">Client-Side</span>
        <span class="badge badge-ghost">Flubber + requestAnimationFrame</span>
      </div>
    </div>
    """
  end

  @impl true
  def handle_event("morph", %{"shape" => shape}, socket) do
    {:noreply, push_event(socket, "morph-to", %{shape: shape})}
  end
end
