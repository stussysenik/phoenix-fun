defmodule PhoenixFunWeb.BreathingGeometryLive do
  use PhoenixFunWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Breathing Geometry")}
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
      <h1 class="text-3xl font-bold mb-2">Breathing Geometry</h1>
      <p class="text-base-content/60 mb-6">Pure CSS keyframes — zero server cost. Every shape breathes independently.</p>

      <div class="card bg-base-200 p-4">
        <svg viewBox="0 0 800 600" class="w-full rounded-lg bg-base-300">
          <defs>
            <radialGradient id="bg-gradient">
              <stop offset="0%" stop-color="oklch(0.3 0.05 270)" />
              <stop offset="100%" stop-color="oklch(0.15 0.02 270)" />
            </radialGradient>
            <filter id="glow">
              <feGaussianBlur stdDeviation="3" result="blur" />
              <feMerge>
                <feMergeNode in="blur" />
                <feMergeNode in="SourceGraphic" />
              </feMerge>
            </filter>
          </defs>

          <rect width="800" height="600" fill="url(#bg-gradient)" />

          <!-- Central mandala -->
          <g transform="translate(400,300)" filter="url(#glow)">
            <!-- Outer ring of rotating polygons -->
            <%= for i <- 0..11 do %>
              <g class="breathing-shape" style={"animation-delay: #{i * 0.25}s"}>
                <polygon
                  points={polygon_points(6, 200, i * 30)}
                  fill="none"
                  stroke={"oklch(0.7 0.2 #{i * 30 + 240})"}
                  stroke-width="1.5"
                  opacity="0.6"
                >
                  <animateTransform
                    attributeName="transform"
                    type="rotate"
                    from={"#{i * 30} 0 0"}
                    to={"#{i * 30 + 360} 0 0"}
                    dur={"#{30 + i * 2}s"}
                    repeatCount="indefinite"
                  />
                </polygon>
              </g>
            <% end %>

            <!-- Middle pulsing circles -->
            <%= for i <- 0..7 do %>
              <circle
                cx="0" cy="0"
                r={80 + i * 15}
                fill="none"
                stroke={"oklch(0.65 0.18 #{i * 45 + 260})"}
                stroke-width="1"
                opacity="0.4"
              >
                <animate
                  attributeName="r"
                  values={"#{80 + i * 15};#{90 + i * 15};#{80 + i * 15}"}
                  dur={"#{3 + i * 0.5}s"}
                  repeatCount="indefinite"
                />
                <animate
                  attributeName="opacity"
                  values="0.4;0.7;0.4"
                  dur={"#{3 + i * 0.5}s"}
                  repeatCount="indefinite"
                />
              </circle>
            <% end %>

            <!-- Inner triangles -->
            <%= for i <- 0..5 do %>
              <polygon
                points={polygon_points(3, 60 + i * 10, i * 60)}
                fill={"oklch(0.7 0.25 #{i * 60 + 270})"}
                opacity="0.15"
              >
                <animateTransform
                  attributeName="transform"
                  type="rotate"
                  from={"#{i * 60} 0 0"}
                  to={"#{i * 60 + if(rem(i, 2) == 0, do: 360, else: -360)} 0 0"}
                  dur={"#{20 + i * 3}s"}
                  repeatCount="indefinite"
                />
                <animate
                  attributeName="opacity"
                  values="0.15;0.35;0.15"
                  dur={"#{4 + i * 0.7}s"}
                  repeatCount="indefinite"
                />
              </polygon>
            <% end %>

            <!-- Center pulsing dot -->
            <circle cx="0" cy="0" r="8" fill="oklch(0.8 0.2 280)">
              <animate attributeName="r" values="8;14;8" dur="2s" repeatCount="indefinite" />
              <animate attributeName="opacity" values="0.8;1;0.8" dur="2s" repeatCount="indefinite" />
            </circle>
          </g>

          <!-- Floating particles -->
          <%= for i <- 0..19 do %>
            <circle
              cx={rem(i * 137, 800)}
              cy={rem(i * 97, 600)}
              r="2"
              fill={"oklch(0.8 0.15 #{rem(i * 50, 360)})"}
              opacity="0.5"
            >
              <animate
                attributeName="cy"
                values={"#{rem(i * 97, 600)};#{rem(i * 97 + 30, 600)};#{rem(i * 97, 600)}"}
                dur={"#{5 + rem(i, 5)}s"}
                repeatCount="indefinite"
              />
              <animate
                attributeName="opacity"
                values="0.5;0.9;0.5"
                dur={"#{3 + rem(i, 4)}s"}
                repeatCount="indefinite"
              />
            </circle>
          <% end %>
        </svg>
      </div>

      <div class="mt-4 flex gap-2">
        <span class="badge badge-success badge-outline">Zero Server Cost</span>
        <span class="badge badge-ghost">Pure CSS + SVG SMIL</span>
      </div>
    </div>
    """
  end

  defp polygon_points(sides, radius, rotation_deg) do
    rotation_rad = rotation_deg * :math.pi() / 180

    0..(sides - 1)
    |> Enum.map(fn i ->
      angle = 2 * :math.pi() * i / sides + rotation_rad
      x = Float.round(radius * :math.cos(angle), 2)
      y = Float.round(radius * :math.sin(angle), 2)
      "#{x},#{y}"
    end)
    |> Enum.join(" ")
  end
end
