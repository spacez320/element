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

  @doc """
  Registers a new file system watcher.
  """
  @impl true
  def handle_cast({:watch, file}, watchers) do
    {:ok, pid} = FileSystem.start_link(dirs: [file])
    FileSystem.subscribe(pid)

    Logger.info("FileSystem started: #{inspect(pid)}")

    {:noreply, Map.put(watchers, file, pid)}
  end

  @doc """
  Restores a file after it is modified outside state.

  This specifically listens for file close events as a way of waiting for writes to finish.
  """
  @impl true
  def handle_info({:file_event, watcher, {path, events}}, watchers)
      when events == [:modified, :closed] do
    Logger.info("Received FileSystem event (#{inspect(events)})): #{inspect(path)}")

    Element.File.restore({:via, Registry, {:element, path}})

    {:noreply, watchers}
  end

  @doc """
  Catch-all file event listener.
  """
  @impl true
  def handle_info({:file_event, _, {path, events}}, watchers) do
    Logger.info("Received FileSystem event (#{inspect(events)})): #{inspect(path)}")

    {:noreply, watchers}
  end

  @doc """
  Starts the watcher GenServer.
  """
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
