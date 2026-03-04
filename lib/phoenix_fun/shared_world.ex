defmodule PhoenixFun.SharedWorld do
  @moduledoc """
  GenServer managing shared physics world state for Animation 8.
  Broadcasts body positions at 30Hz via PubSub.
  """
  use GenServer

  @tick_ms div(1000, 30)
  @topic "shared_world"
  @gravity 0.5
  @damping 0.98
  @max_bodies 50

  # Client API

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, %{}, name: __MODULE__)
  end

  def add_body(body) do
    GenServer.call(__MODULE__, {:add_body, body})
  end

  def apply_force(body_id, fx, fy) do
    GenServer.cast(__MODULE__, {:apply_force, body_id, fx, fy})
  end

  def get_state do
    GenServer.call(__MODULE__, :get_state)
  end

  def topic, do: @topic

  # Server

  @impl true
  def init(_) do
    schedule_tick()
    {:ok, %{bodies: %{}, next_id: 1}}
  end

  @impl true
  def handle_call({:add_body, params}, _from, state) do
    if map_size(state.bodies) >= @max_bodies do
      {:reply, {:error, :max_bodies}, state}
    else
      id = state.next_id

      body = %{
        id: id,
        x: params[:x] || 400.0,
        y: params[:y] || 100.0,
        vx: params[:vx] || 0.0,
        vy: params[:vy] || 0.0,
        radius: params[:radius] || 20.0,
        color: params[:color] || random_color(),
        shape: params[:shape] || "circle"
      }

      new_state = %{state | bodies: Map.put(state.bodies, id, body), next_id: id + 1}
      {:reply, {:ok, id}, new_state}
    end
  end

  def handle_call(:get_state, _from, state) do
    {:reply, Map.values(state.bodies), state}
  end

  @impl true
  def handle_cast({:apply_force, body_id, fx, fy}, state) do
    bodies =
      Map.update(state.bodies, body_id, nil, fn
        nil -> nil
        body -> %{body | vx: body.vx + fx, vy: body.vy + fy}
      end)

    {:noreply, %{state | bodies: bodies}}
  end

  @impl true
  def handle_info(:tick, state) do
    schedule_tick()
    bodies = state.bodies |> Enum.map(fn {id, b} -> {id, step(b)} end) |> Map.new()
    broadcast(bodies)
    {:noreply, %{state | bodies: bodies}}
  end

  defp schedule_tick, do: Process.send_after(self(), :tick, @tick_ms)

  defp step(body) do
    vy = (body.vy + @gravity) * @damping
    vx = body.vx * @damping
    x = body.x + vx
    y = body.y + vy

    # Bounce off walls (800x600 canvas)
    {x, vx} = bounce(x, vx, body.radius, 800.0)
    {y, vy} = bounce(y, vy, body.radius, 600.0)

    %{body | x: x, y: y, vx: vx, vy: vy}
  end

  defp bounce(pos, vel, radius, max) do
    cond do
      pos - radius < 0 -> {radius, abs(vel) * 0.8}
      pos + radius > max -> {max - radius, -abs(vel) * 0.8}
      true -> {pos, vel}
    end
  end

  defp broadcast(bodies) do
    payload = bodies |> Map.values() |> Enum.map(&serialize_body/1)
    Phoenix.PubSub.broadcast(PhoenixFun.PubSub, @topic, {:world_update, payload})
  end

  defp serialize_body(b) do
    %{id: b.id, x: round(b.x * 10) / 10, y: round(b.y * 10) / 10,
      radius: b.radius, color: b.color, shape: b.shape}
  end

  defp random_color do
    Enum.random(["#6366f1", "#ec4899", "#14b8a6", "#f59e0b", "#8b5cf6", "#ef4444", "#06b6d4"])
  end
end
