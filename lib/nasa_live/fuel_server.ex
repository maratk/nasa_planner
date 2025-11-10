defmodule NasaLive.FuelServer do
  @moduledoc """
  GenServer for accumulating fuel calculations.
  """

  use GenServer

  def child_spec(opts) do
    %{
      id: __MODULE__,
      start: {__MODULE__, :start_link, [0, opts]},
      type: :worker,
      restart: :permanent
    }
  end

  def start_link(initial_state \\ 0, opts \\ []) do
    GenServer.start_link(__MODULE__, initial_state, opts)
  end

  def add(server \\ __MODULE__, value) do
    GenServer.call(server, {:add, value})
  end

  def sum(server \\ __MODULE__) do
    GenServer.call(server, :sum)
  end

  def reset(server \\ __MODULE__) do
    GenServer.call(server, :reset)
  end

  @impl true
  def init(initial_state) do
    {:ok, initial_state}
  end

  @impl true
  def handle_call({:add, value}, _from, state) do
    new_state = state + value
    {:reply, new_state, new_state}
  end

  @impl true
  def handle_call(:sum, _from, state) do
    {:reply, state, state}
  end

  @impl true
  def handle_call(:reset, _from, _state) do
    {:reply, :ok, 0}
  end
end
