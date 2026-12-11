defmodule Element.CLI do
  def main(argv) do
    Optimus.new!(
      name: "element",
      version: "0.1.0",
      subcommands: [
        run: [
          name: "run"
        ]
      ]
    )
    |> Optimus.parse!(argv)
    |> IO.inspect()
  end
end
