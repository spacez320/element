defmodule Element.File do
  @moduledoc """
  This is file management for Element.
  """

  use Element.State.Agent

  require Logger

  @doc """
  Starts the file agent and notifies the watcher.
  """
  @impl true
  def start_link(opts) do
    {:via, Registry, {:element, file}} = opts[:name]

    # Notify the watcher
    Element.Watcher.watch(file)

    # Populate state
    Agent.start_link(
      fn ->
        case File.read(file) do
          {:ok, contents} -> %{contents: contents, file: file}
          {:error, :enoent} -> %{contents: nil, file: file}
        end
      end,
      opts
    )
  end

  @doc """
  This deletes a file and sets its state to nil.

  Returns the contents of the file.
  """
  @impl true
  def delete(file) do
    Agent.get_and_update(file, fn state ->
      :ok = File.rm(Map.get(state, :file))
      {Map.get(state, :contents), Map.put(state, :contents, nil)}
    end)
  end

  @doc """
  This retrieves the contents of a file from state.

  Returns the contents of the file.
  """
  @impl true
  def get(file) do
    Agent.get(file, &Map.get(&1, :contents))
  end

  @doc """
  This updates the contents of a file and state.
  """
  @impl true
  def put(file, contents) do
    Agent.update(file, fn state ->
      :ok = File.write(Map.get(state, :file), contents)
      Map.put(state, :contents, contents)
    end)
  end

  @doc """
  This restores the contents of a file from its state.
  """
  @impl true
  def restore(file) do
    Agent.get(file, fn state ->
      state_contents = Map.get(state, :contents)

      case File.read(Map.get(state, :file)) do
        {:ok, contents} when contents != state_contents ->
          :ok = File.write(Map.get(state, :file), state_contents)

        {:ok, _} ->
          :ok

        {:error, _} ->
          :error
      end
    end)
  end
end
