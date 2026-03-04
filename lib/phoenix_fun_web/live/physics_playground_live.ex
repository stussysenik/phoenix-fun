defmodule PhoenixFunWeb.PhysicsPlaygroundLive do
  use PhoenixFunWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Elastic Physics")}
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
      <h1 class="text-3xl font-bold mb-2">Elastic Physics Playground</h1>
      <p class="text-base-content/60 mb-6">Click and drag to interact with the cloth. Verlet integration keeps everything connected.</p>

      <div class="card bg-base-200 p-4">
        <div id="physics-playground" phx-hook="PhysicsPlayground" class="w-full cursor-grab active:cursor-grabbing">
          <svg viewBox="0 0 800 600" class="w-full rounded-lg bg-base-300">
            <rect width="800" height="600" fill="oklch(0.13 0.03 220)" />
          </svg>
        </div>

        <div class="flex justify-center gap-3 mt-4">
          <button phx-click="reset-cloth" class="btn btn-sm btn-outline">Reset</button>
          <button phx-click="toggle-gravity" class="btn btn-sm btn-outline">Toggle Gravity</button>
          <button phx-click="add-ball" class="btn btn-sm btn-outline">Drop Ball</button>
        </div>
      </div>

      <div class="mt-4 flex gap-2">
        <span class="badge badge-info badge-outline">Client-Side</span>
        <span class="badge badge-ghost">Verlet Integration</span>
      </div>
    </div>
    """
  end

  @impl true
  def handle_event("reset-cloth", _params, socket) do
    {:noreply, push_event(socket, "reset", %{})}
  end

  def handle_event("toggle-gravity", _params, socket) do
    {:noreply, push_event(socket, "toggle-gravity", %{})}
  end

  def handle_event("add-ball", _params, socket) do
    {:noreply, push_event(socket, "add-ball", %{})}
  end
end
