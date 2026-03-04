defmodule PhoenixFunWeb.HomeLive do
  use PhoenixFunWeb, :live_view

  @animations [
    %{
      path: "/breathing-geometry",
      title: "Breathing Geometry",
      description: "Pure CSS keyframes animating SVG paths in a hypnotic breathing pattern",
      tier: :static,
      icon: "hero-sparkles",
      colors: ["#6366f1", "#8b5cf6", "#a78bfa"]
    },
    %{
      path: "/morph-gallery",
      title: "SVG Morphing",
      description: "Smooth shape transitions using path interpolation with Flubber",
      tier: :client,
      icon: "hero-arrow-path-rounded-square",
      colors: ["#ec4899", "#f472b6", "#f9a8d4"]
    },
    %{
      path: "/particle-constellation",
      title: "Particle Constellation",
      description: "Mouse-reactive particles forming connections in a starfield",
      tier: :static,
      icon: "hero-star",
      colors: ["#14b8a6", "#2dd4bf", "#5eead4"]
    },
    %{
      path: "/flow-field",
      title: "Generative Flow Field",
      description: "Simplex noise-driven flowing paths creating organic patterns",
      tier: :client,
      icon: "hero-beaker",
      colors: ["#f59e0b", "#fbbf24", "#fcd34d"]
    },
    %{
      path: "/physics-playground",
      title: "Elastic Physics",
      description: "Verlet integration cloth simulation with interactive dragging",
      tier: :client,
      icon: "hero-cube-transparent",
      colors: ["#06b6d4", "#22d3ee", "#67e8f9"]
    },
    %{
      path: "/audio-reactive",
      title: "Audio Reactive",
      description: "Web Audio API frequency analysis driving SVG waveform visualizations",
      tier: :static,
      icon: "hero-musical-note",
      colors: ["#ef4444", "#f87171", "#fca5a5"]
    },
    %{
      path: "/collaborative-garden",
      title: "Cursor Garden",
      description: "Plant flowers with your cursor — shared with all connected viewers in real-time",
      tier: :collaborative,
      icon: "hero-cursor-arrow-ripple",
      colors: ["#8b5cf6", "#a78bfa", "#c4b5fd"]
    },
    %{
      path: "/shared-world",
      title: "Shared World",
      description: "Server-authoritative physics world synchronized across all viewers at 30Hz",
      tier: :collaborative,
      icon: "hero-globe-alt",
      colors: ["#6366f1", "#818cf8", "#a5b4fc"]
    }
  ]

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Gallery", animations: @animations)}
  end

  @impl true
  def handle_info(%{event: "presence_diff"}, socket) do
    count = PhoenixFun.Presence.list("viewers") |> map_size()
    {:noreply, assign(socket, :viewer_count, count)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="max-w-6xl mx-auto">
      <div class="text-center mb-12">
        <h1 class="text-4xl md:text-5xl font-bold bg-gradient-to-r from-primary via-accent to-secondary bg-clip-text text-transparent mb-4">
          SVG Animation Showcase
        </h1>
        <p class="text-base-content/60 text-lg max-w-2xl mx-auto">
          8 interactive animations powered by Phoenix LiveView, built to handle 10k+ concurrent viewers.
          Most render client-side at 60fps with zero server cost.
        </p>
      </div>

      <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
        <.link :for={anim <- @animations} navigate={anim.path} class="group">
          <div class="card bg-base-200 hover:bg-base-300/80 transition-all duration-300 hover:scale-[1.02] hover:shadow-xl h-full">
            <div class="card-body p-5">
              <div class="flex items-start justify-between mb-3">
                <div
                  class="w-10 h-10 rounded-lg flex items-center justify-center"
                  style={"background: linear-gradient(135deg, #{Enum.at(anim.colors, 0)}, #{Enum.at(anim.colors, 1)})"}
                >
                  <.icon name={anim.icon} class="size-5 text-white" />
                </div>
                <.tier_badge tier={anim.tier} />
              </div>
              <h2 class="card-title text-base group-hover:text-primary transition-colors">
                {anim.title}
              </h2>
              <p class="text-sm text-base-content/60 leading-relaxed">
                {anim.description}
              </p>
              <!-- Mini preview animation -->
              <div class="mt-3 h-16 rounded-lg overflow-hidden opacity-60 group-hover:opacity-100 transition-opacity"
                   style={"background: linear-gradient(135deg, #{Enum.at(anim.colors, 0)}20, #{Enum.at(anim.colors, 2)}20)"}>
                <svg viewBox="0 0 200 64" class="w-full h-full">
                  <.card_preview colors={anim.colors} />
                </svg>
              </div>
            </div>
          </div>
        </.link>
      </div>
    </div>
    """
  end

  defp tier_badge(assigns) do
    {text, class} = case assigns.tier do
      :static -> {"Zero Cost", "badge-success"}
      :client -> {"Client-Side", "badge-info"}
      :collaborative -> {"Collaborative", "badge-warning"}
    end

    assigns = assign(assigns, text: text, class: class)

    ~H"""
    <span class={"badge badge-sm #{@class} badge-outline"}>
      {@text}
    </span>
    """
  end

  defp card_preview(assigns) do
    ~H"""
    <g>
      <circle :for={i <- 0..4}
        cx={20 + i * 40}
        cy="32"
        r={6 + i}
        fill={Enum.at(@colors, rem(i, 3))}
        opacity="0.6"
      >
        <animate
          attributeName="r"
          values={"#{6 + i};#{10 + i};#{6 + i}"}
          dur={"#{1.5 + i * 0.3}s"}
          repeatCount="indefinite"
        />
      </circle>
    </g>
    """
  end
end
