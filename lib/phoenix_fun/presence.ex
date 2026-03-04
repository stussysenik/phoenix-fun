defmodule PhoenixFun.Presence do
  use Phoenix.Presence,
    otp_app: :phoenix_fun,
    pubsub_server: PhoenixFun.PubSub
end
