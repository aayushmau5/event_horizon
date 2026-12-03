defmodule EventHorizon.RateLimiter do
  @moduledoc """
  Fixed-window rate limiter backed by a public ETS table.

  Counters are local to the node and reset on restart.
  """

  use GenServer

  @table __MODULE__
  @sweep_interval :timer.minutes(1)

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, [], name: __MODULE__)
  end

  @doc """
  Records a hit for `key` in `bucket` and checks it against `limit` hits per `window_ms`.

  Returns `:ok` while the key is within the limit, `{:error, :rate_limited}` after.
  """
  def hit(bucket, key, limit, window_ms) do
    now = System.system_time(:millisecond)
    window = div(now, window_ms)
    expires_at = (window + 1) * window_ms
    entry_key = {bucket, key, window}

    count = :ets.update_counter(@table, entry_key, {2, 1}, {entry_key, 0, expires_at})

    if count <= limit, do: :ok, else: {:error, :rate_limited}
  end

  @impl true
  def init(_opts) do
    :ets.new(@table, [:named_table, :public, :set, write_concurrency: true])
    schedule_sweep()
    {:ok, nil}
  end

  @impl true
  def handle_info(:sweep, state) do
    now = System.system_time(:millisecond)
    :ets.select_delete(@table, [{{:_, :_, :"$1"}, [{:"=<", :"$1", now}], [true]}])
    schedule_sweep()
    {:noreply, state}
  end

  defp schedule_sweep, do: Process.send_after(self(), :sweep, @sweep_interval)
end
