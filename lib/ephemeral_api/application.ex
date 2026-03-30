defmodule EphemeralApi.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      EphemeralApiWeb.Telemetry,
      EphemeralApi.Repo,
      {DNSCluster, query: Application.get_env(:ephemeral_api, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: EphemeralApi.PubSub},

      {Oban, Application.fetch_env!(:ephemeral_api, Oban)},

      # Start a worker by calling: EphemeralApi.Worker.start_link(arg)
      # {EphemeralApi.Worker, arg},

      # Start to serve requests, typically the last entry
      EphemeralApiWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: EphemeralApi.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    EphemeralApiWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
