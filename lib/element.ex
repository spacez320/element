defmodule Element do
  use Application

  @impl true
  def start(_type, _args) do
    Supervisor.start_link(
      [
        {Registry, name: :element, keys: :unique},
        {DynamicSupervisor, name: Element.FileSupervisor, strategy: :one_for_one},
        {Element.Watcher, name: {:via, Registry, {:element, Element.Watcher}}}
      ],
      strategy: :one_for_one
    )
  end
end
