defmodule PhoenixFunWeb.CollaborativeGardenLive do
  use PhoenixFunWeb, :live_view

  @topic "garden"

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Phoenix.PubSub.subscribe(PhoenixFun.PubSub, @topic)
      PhoenixFun.Presence.track(self(), @topic, socket.id, %{
        color: random_color(),
        x: 400,
        y: 300
      })
    end

    cursors = PhoenixFun.Presence.list(@topic)

    {:ok, assign(socket,
      page_title: "Cursor Garden",
      flowers: [],
      cursors: cursors,
      my_color: random_color()
    )}
  end

  @impl true
  def handle_info(%{event: "presence_diff"}, socket) do
    cursors = PhoenixFun.Presence.list(@topic)
    viewer_count = PhoenixFun.Presence.list("viewers") |> map_size()
    {:noreply, assign(socket, cursors: cursors, viewer_count: viewer_count)}
  end

  def handle_info({:flower_planted, flower}, socket) do
    flowers = [flower | socket.assigns.flowers] |> Enum.take(200)
    {:noreply, assign(socket, :flowers, flowers)}
  end

  @impl true
  def handle_event("cursor-move", %{"x" => x, "y" => y}, socket) do
    PhoenixFun.Presence.update(self(), @topic, socket.id, fn meta ->
      %{meta | x: x, y: y}
    end)
    {:noreply, socket}
  end

  def handle_event("plant-flower", %{"x" => x, "y" => y}, socket) do
    flower = %{
      x: x, y: y,
      color: socket.assigns.my_color,
      petals: Enum.random(5..8),
      size: Enum.random(8..16),
      id: System.unique_integer([:positive])
    }

    Phoenix.PubSub.broadcast(PhoenixFun.PubSub, @topic, {:flower_planted, flower})
    {:noreply, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="max-w-4xl mx-auto">
      <h1 class="text-3xl font-bold mb-2">Collaborative Cursor Garden</h1>
      <p class="text-base-content/60 mb-6">Move your cursor to see others. Click to plant a flower visible to everyone.</p>

      <div class="card bg-base-200 p-4">
        <div id="collaborative-garden" phx-hook="CollaborativeGarden" class="w-full cursor-crosshair">
          <svg viewBox="0 0 800 600" class="w-full rounded-lg bg-base-300"
               phx-mousemove="cursor-move" phx-click="plant-flower"
               phx-value-x="" phx-value-y="">
            <defs>
              <radialGradient id="garden-bg">
                <stop offset="0%" stop-color="oklch(0.2 0.04 150)" />
                <stop offset="100%" stop-color="oklch(0.12 0.02 160)" />
              </radialGradient>
            </defs>
            <rect width="800" height="600" fill="url(#garden-bg)" />

            <!-- Ground -->
            <ellipse cx="400" cy="580" rx="380" ry="40" fill="oklch(0.25 0.06 140)" opacity="0.5" />

            <!-- Flowers -->
            <g :for={flower <- @flowers}>
              <.flower x={flower.x} y={flower.y} color={flower.color} petals={flower.petals} size={flower.size} />
            </g>

            <!-- Other cursors -->
            <g :for={{id, %{metas: [meta | _]}} <- @cursors} :if={id != @socket.id}>
              <circle cx={meta.x} cy={meta.y} r="6" fill={meta.color} opacity="0.8">
                <animate attributeName="r" values="6;8;6" dur="1.5s" repeatCount="indefinite" />
              </circle>
              <circle cx={meta.x} cy={meta.y} r="12" fill="none" stroke={meta.color} stroke-width="1" opacity="0.3">
                <animate attributeName="r" values="12;18;12" dur="1.5s" repeatCount="indefinite" />
              </circle>
            </g>

            <text x="400" y="30" text-anchor="middle" fill="oklch(0.6 0 0)" font-size="14">
              Click anywhere to plant a flower
            </text>
          </svg>
        </div>
      </div>

      <div class="mt-4 flex gap-2">
        <span class="badge badge-warning badge-outline">Collaborative</span>
        <span class="badge badge-ghost">Phoenix.Presence + PubSub</span>
        <span class="badge badge-ghost">{map_size(@cursors)} in garden</span>
      </div>
    </div>
    """
  end

  defp flower(assigns) do
    ~H"""
    <g transform={"translate(#{@x}, #{@y})"}>
      <line x1="0" y1="0" x2="0" y2={@size * 2} stroke="oklch(0.4 0.1 140)" stroke-width="2" />
      <%= for i <- 0..(@petals - 1) do %>
        <ellipse
          cx={@size * 0.7 * :math.cos(2 * :math.pi() * i / @petals)}
          cy={@size * 0.7 * :math.sin(2 * :math.pi() * i / @petals)}
          rx={@size * 0.4}
          ry={@size * 0.2}
          fill={@color}
          opacity="0.7"
          transform={"rotate(#{i * 360 / @petals})"}
        >
          <animate
            attributeName="opacity"
            values="0.7;0.9;0.7"
            dur={"#{2 + rem(i, 3)}s"}
            repeatCount="indefinite"
          />
        </ellipse>
      <% end %>
      <circle cx="0" cy="0" r={@size * 0.25} fill="oklch(0.8 0.15 80)" />
    </g>
    """
  end

  defp random_color do
    Enum.random(["#6366f1", "#ec4899", "#14b8a6", "#f59e0b", "#8b5cf6", "#ef4444", "#06b6d4", "#10b981"])
  end
end
