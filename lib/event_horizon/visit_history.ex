defmodule EventHorizon.VisitHistory do
  @moduledoc """
  Reads the dashboard's daily site counts once per refresh for all visitors.
  """

  @days 30

  def fetch do
    prefix =
      Application.get_env(:event_horizon, :remote_node_prefix) ||
        System.get_env("DNS_CLUSTER_BASENAME", "phoenix-aayushsahu-com")

    node = Enum.find(Node.list(), &String.starts_with?(Atom.to_string(&1), prefix))

    if node, do: fetch_rows(node), else: :unavailable
  end

  defp fetch_rows(node) do
    rows =
      :erpc.call(
        node,
        Accumulator.Stats,
        :get_daily_stats_for_last_n_days,
        ["main", @days],
        3_000
      )

    if is_list(rows) and Enum.all?(rows, &valid_row?/1), do: rows, else: :unavailable
  catch
    _, _ -> :unavailable
  end

  defp valid_row?(%{date: %Date{}, views: views}), do: is_integer(views) and views >= 0
  defp valid_row?(_), do: false

  # A brief outage can reuse today's snapshot, but never label yesterday as today.
  def resolve(:unavailable, previous, today) do
    case List.last(previous) do
      %{date: ^today} -> previous
      _ -> []
    end
  end

  def resolve([], _, _), do: []

  def resolve(rows, _, today) do
    counts = Map.new(rows, &{&1.date, &1.views})

    for offset <- (1 - @days)..0 do
      date = Date.add(today, offset)
      %{date: date, visits: Map.get(counts, date, 0)}
    end
  end
end
