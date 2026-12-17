defmodule Element.Watcher do
  @moduledoc """
  This implements watchers for Element states and auto-remediation.
  """

  use GenServer

  require Logger

  @impl true
  def init(_args) do
    Logger.info("Element.Watcher started: #{inspect(self())}")
    {:ok, []}
  end

  @impl true
  def handle_cast({:watch, _file}, _) do
    {:noreply, []}
  end

  def start_link(opts) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  @doc """
  This adds a file to the list of things to watch and auto-remediate.
  """
  def watch(file) do
    GenServer.cast(__MODULE__, {:watch, file})
  end
end
