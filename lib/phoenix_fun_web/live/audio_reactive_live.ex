defmodule PhoenixFunWeb.AudioReactiveLive do
  use PhoenixFunWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Audio Reactive")}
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
      <h1 class="text-3xl font-bold mb-2">Audio-Reactive Waveform</h1>
      <p class="text-base-content/60 mb-6">Uses your microphone or a generated tone. Frequency data drives the SVG visualization.</p>

      <div class="card bg-base-200 p-4">
        <div id="audio-reactive" phx-hook="AudioReactive" class="w-full">
          <svg viewBox="0 0 800 600" class="w-full rounded-lg bg-base-300">
            <defs>
              <linearGradient id="audio-gradient" x1="0%" y1="0%" x2="100%" y2="0%">
                <stop offset="0%" stop-color="#ef4444" />
                <stop offset="50%" stop-color="#f59e0b" />
                <stop offset="100%" stop-color="#6366f1" />
              </linearGradient>
            </defs>
            <rect width="800" height="600" fill="oklch(0.1 0.02 0)" />
            <text x="400" y="300" text-anchor="middle" fill="oklch(0.5 0 0)" font-size="16">
              Click "Start Audio" to begin
            </text>
          </svg>
        </div>

        <div class="flex justify-center gap-3 mt-4">
          <button phx-click="start-audio" class="btn btn-sm btn-primary">Start Audio</button>
          <button phx-click="stop-audio" class="btn btn-sm btn-outline">Stop</button>
          <select phx-change="change-mode" class="select select-sm select-bordered">
            <option value="bars">Bars</option>
            <option value="wave">Waveform</option>
            <option value="circular">Circular</option>
            <option value="terrain">Terrain</option>
          </select>
        </div>
      </div>

      <div class="mt-4 flex gap-2">
        <span class="badge badge-success badge-outline">Zero Server Cost</span>
        <span class="badge badge-ghost">Web Audio API</span>
      </div>
    </div>
    """
  end

  @impl true
  def handle_event("start-audio", _params, socket) do
    {:noreply, push_event(socket, "start-audio", %{})}
  end

  def handle_event("stop-audio", _params, socket) do
    {:noreply, push_event(socket, "stop-audio", %{})}
  end

  def handle_event("change-mode", %{"value" => mode}, socket) do
    {:noreply, push_event(socket, "change-mode", %{mode: mode})}
  end
end
