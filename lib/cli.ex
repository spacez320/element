defmodule Element.CLI do
  @moduledoc """
  The CLI interface for Element.
  """

  def main(argv) do
    optimus =
      Optimus.new!(
        name: "element",
        version: "0.1.0",
        subcommands: [
          run: [
            name: "run",
            args: [
              file: [
                parser: :string,
                required: true
              ],
              contents: [
                parser: :string,
                required: true
              ]
            ],
            flags: [
              once: [
                long: "--once"
              ]
            ]
          ]
        ]
      )

    case Optimus.parse!(optimus, argv) do
      {[:run], args} ->
        run(args)
    end
  end

  @doc """
  The run subcommand to execute once and exit.
  """
  defp run(%Optimus.ParseResult{args: %{file: file, contents: contents}, flags: %{once: true}}) do
    Application.ensure_all_started(:element)

    case Element.File.start_link(name: {:via, Registry, {Element.File, file}}) do
      {:ok, pid} ->
        IO.puts("Started File agent: #{inspect(pid)}")
        Element.File.put(pid, contents)
        Element.File.get(pid)

      {:error, reason} ->
        IO.puts("Failed to start File agent: #{inspect(reason)}")
    end
  end

  @doc """
  The run subcommand to execute as a service.
  """
  defp run(%Optimus.ParseResult{args: %{file: file, contents: contents}}) do
    Application.ensure_all_started(:element)

    case DynamicSupervisor.start_child(
           Element.FileSupervisor,
           {Element.File, name: {:via, Registry, {Element.File, file}}}
         ) do
      {:ok, pid} ->
        IO.puts("Started File agent: #{inspect(pid)}")
        Element.File.put(pid, contents)
        Element.File.get(pid)

      {:error, reason} ->
        IO.puts("Failed to start File agent: #{inspect(reason)}")
    end

    Process.sleep(:infinity)
  end
end
