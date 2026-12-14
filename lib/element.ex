defmodule Element do
  use Application

  @impl true
  def start(_type, _args) do
    Supervisor.start_link(
      [
        {Registry, name: Element.File, keys: :unique},
        {DynamicSupervisor, name: Element.FileSupervisor, strategy: :one_for_one}
      ],
      strategy: :one_for_one
    )
  end
end
