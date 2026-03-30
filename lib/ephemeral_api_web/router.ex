defmodule EphemeralApiWeb.Router do
  use EphemeralApiWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/api", EphemeralApiWeb do
    pipe_through :api

    post "/secrets", SecretController, :create

    get "/secrets/:id", SecretController, :show
  end

  if Application.compile_env(:ephemeral_api, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through [:fetch_session, :protect_from_forgery]
      live_dashboard "/dashboard", metrics: EphemeralApiWeb.Telemetry
    end
  end
end
