defmodule PhoenixFunWeb.Hooks.ViewerCount do
  @moduledoc """
  LiveView on_mount hook that tracks viewer count via PubSub.
  """
  import Phoenix.LiveView
  import Phoenix.Component

  @topic "viewers"

  def on_mount(:default, _params, _session, socket) do
    if connected?(socket) do
      Phoenix.PubSub.subscribe(PhoenixFun.PubSub, @topic)
      :ok = PhoenixFun.Presence.track(self(), @topic, socket.id, %{
        joined_at: System.system_time(:second)
      })
    end

    count = PhoenixFun.Presence.list(@topic) |> map_size()
    {:cont, assign(socket, :viewer_count, count)}
  end
end
