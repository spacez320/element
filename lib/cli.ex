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

    case Optimus.parse!(argv) do
      {:ok, something} -> IO.inspect(something)
    end
  end

  defp run(argv) do
  end
end
