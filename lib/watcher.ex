defmodule Element.Watcher do
  @moduledoc """
  This implements watchers for Element states and auto-remediation.
  """

  use GenServer

  require Logger

  @impl true
  def init(_args) do
    Logger.info("Element.Watcher started: #{inspect(self())}")
    {:ok, %{}}
  end

  @impl true
  def handle_cast({:watch, file}, watchers) do
    {:ok, pid} = FileSystem.start_link(dirs: [file])
    FileSystem.subscribe(pid)

    Logger.info("FileSystem started: #{inspect(pid)}")

    {:noreply, Map.put(watchers, file, pid)}
  end

  @impl true
  def handle_info({:file_event, watcher, {path, events}}, watchers)
      when events == [:modified, :closed] do
    Logger.info("Received FileSystem event (#{inspect(events)})): #{inspect(path)}")

    Logger.info("Watcher: #{inspect(watcher)}")
    Logger.info("Watchers: #{inspect(watchers)}")

    {:noreply, watchers}
  end

  @impl true
  def handle_info({:file_event, _, {path, events}}, watchers) do
    Logger.info("Received FileSystem event (#{inspect(events)})): #{inspect(path)}")

    {:noreply, watchers}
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
