defmodule Element do
  use Application

  def start(_type, _args) do
    # Define the children that will be supervised
    children = [
      # Registry defines process names for Element.File Agents
      {Registry, name: Element.File, keys: :unique},
      # DynamicSupervisor allows starting File agents on demand
      {DynamicSupervisor, name: Element.FileSupervisor, strategy: :one_for_one}
    ]

    Supervisor.start_link(children, strategy: :one_for_one)
  end
end
