defmodule Element.State do
  @moduledoc """
  A behaviour defining a stateful entity.
  """

  @callback delete(name :: any()) :: :ok
  @callback get(name :: any()) :: any()
  @callback put(name :: any(), contents :: any()) :: :ok
  @callback restore(name :: any()) :: :ok | {:error, any()}
  @callback start_link(opts :: list()) :: {:ok, pid()} | {:error, any()}
end

defmodule Element.State.Agent do
  @moduledoc """
  A macro defining baseline stateful functionality using Agents.
  """

  defmacro __using__(_opts) do
    quote do
      use Agent
      @behaviour Element.State
    end
  end
end
