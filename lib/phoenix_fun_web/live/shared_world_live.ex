defmodule PhoenixFunWeb.SharedWorldLive do
  use PhoenixFunWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Phoenix.PubSub.subscribe(PhoenixFun.PubSub, PhoenixFun.SharedWorld.topic())
    end

    bodies = PhoenixFun.SharedWorld.get_state()

    {:ok, assign(socket,
      page_title: "Shared World",
      bodies: bodies
    )}
  end

  @impl true
  def handle_info({:world_update, bodies}, socket) do
    {:noreply, push_event(socket, "world-update", %{bodies: bodies})}
  end

  def handle_info(%{event: "presence_diff"}, socket) do
    count = PhoenixFun.Presence.list("viewers") |> map_size()
    {:noreply, assign(socket, :viewer_count, count)}
  end

  @impl true
  def handle_event("add-body", %{"x" => x, "y" => y}, socket) do
    shape = Enum.random(["circle", "square", "triangle"])
    case PhoenixFun.SharedWorld.add_body(%{x: x, y: y, shape: shape}) do
      {:ok, _id} -> {:noreply, socket}
      {:error, :max_bodies} ->
        {:noreply, put_flash(socket, :error, "Max 50 bodies reached!")}
    end
  end

  def handle_event("apply-force", %{"id" => id, "fx" => fx, "fy" => fy}, socket) do
    PhoenixFun.SharedWorld.apply_force(id, fx, fy)
    {:noreply, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="max-w-4xl mx-auto">
      <h1 class="text-3xl font-bold mb-2">Shared Physics World</h1>
      <p class="text-base-content/60 mb-6">Click to spawn shapes. Physics runs on the server at 30Hz, synced to all viewers.</p>

      <div class="card bg-base-200 p-4">
        <div id="shared-world" phx-hook="SharedWorld" class="w-full cursor-pointer">
          <svg viewBox="0 0 800 600" class="w-full rounded-lg bg-base-300">
            <defs>
              <filter id="world-shadow">
                <feDropShadow dx="2" dy="2" stdDeviation="3" flood-opacity="0.3" />
              </filter>
            </defs>
            <rect width="800" height="600" fill="oklch(0.13 0.03 260)" />

            <!-- Ground line -->
            <line x1="0" y1="598" x2="800" y2="598" stroke="oklch(0.3 0.05 260)" stroke-width="4" />

            <!-- Bodies rendered client-side by hook -->
            <g id="world-bodies" filter="url(#world-shadow)"></g>

            <text x="400" y="30" text-anchor="middle" fill="oklch(0.5 0 0)" font-size="14">
              Click anywhere to spawn a shape ({length(@bodies)}/50)
            </text>
          </svg>
        </div>
      </div>

      <div class="mt-4 flex gap-2">
        <span class="badge badge-warning badge-outline">Collaborative</span>
        <span class="badge badge-ghost">Server GenServer @ 30Hz</span>
        <span class="badge badge-ghost">{length(@bodies)} bodies</span>
      </div>
    </div>
    """
  end
end
