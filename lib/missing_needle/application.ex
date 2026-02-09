defmodule MissingNeedle.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      MissingNeedleWeb.Telemetry,
      MissingNeedle.Repo,
      {DNSCluster, query: Application.get_env(:missing_needle, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: MissingNeedle.PubSub},
      # Start a worker by calling: MissingNeedle.Worker.start_link(arg)
      # {MissingNeedle.Worker, arg},
      # Start to serve requests, typically the last entry
      MissingNeedleWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: MissingNeedle.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    MissingNeedleWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
