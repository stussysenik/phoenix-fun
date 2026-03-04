defmodule PhoenixFunWeb.Router do
  use PhoenixFunWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {PhoenixFunWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  scope "/", PhoenixFunWeb do
    pipe_through :browser

    live_session :default, on_mount: [{PhoenixFunWeb.Hooks.ViewerCount, :default}] do
      live "/", HomeLive, :index
      live "/breathing-geometry", BreathingGeometryLive, :index
      live "/morph-gallery", MorphGalleryLive, :index
      live "/particle-constellation", ParticleConstellationLive, :index
      live "/flow-field", FlowFieldLive, :index
      live "/physics-playground", PhysicsPlaygroundLive, :index
      live "/audio-reactive", AudioReactiveLive, :index
      live "/collaborative-garden", CollaborativeGardenLive, :index
      live "/shared-world", SharedWorldLive, :index
    end
  end

  if Application.compile_env(:phoenix_fun, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser
      live_dashboard "/dashboard", metrics: PhoenixFunWeb.Telemetry
    end
  end
end
