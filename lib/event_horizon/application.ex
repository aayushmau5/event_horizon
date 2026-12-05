defmodule EventHorizon.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children =
      [
        EventHorizonWeb.Telemetry,
        {DNSCluster, query: Application.get_env(:event_horizon, :dns_cluster_query) || :ignore},
        {Phoenix.PubSub, name: EventHorizon.PubSub, adapter: Phoenix.PubSub.PG2},
        EventHorizon.Presence,
        EventHorizon.Pulse,
        EventHorizon.ChatBuffer,
        {Task.Supervisor, name: EventHorizon.TaskSupervisor},
        EventHorizon.ChatAmbient,
        EventHorizon.ChatNotifier,
        EventHorizon.RateLimiter,
        {Registry, keys: :duplicate, name: EventHorizon.SocketRegistry},
        EventHorizon.Latency,
        # Start to serve requests, typically the last entry
        EventHorizonWeb.Endpoint
      ]

    children =
      if Application.get_env(:event_horizon, :ecto_enabled, true) do
        # Add repo before Endpoint
        List.insert_at(children, -2, EventHorizon.Repo)
      else
        children
      end

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: EventHorizon.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    EventHorizonWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
