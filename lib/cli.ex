defmodule Element.CLI do
  @moduledoc """
  The CLI interface for Element.
  """

  require Logger

  def main(argv) do
    case parse(argv) do
      :ok -> System.halt(0)
      :error -> System.halt(1)
    end
  end

  def parse(argv) do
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

    case Optimus.parse(optimus, argv) do
      {:ok, [:run], args} ->
        # Run subcommand
        run(args)
        :ok

      {:ok, _} ->
        # No subcommand
        IO.puts(Optimus.help(optimus))
        :ok

      :help ->
        # Help subcommand
        IO.puts(Optimus.help(optimus))
        :ok

      _ ->
        # Anything else
        IO.puts(Optimus.help(optimus))
        :error
    end
  end

  # The run subcommand to execute once and exit.
  defp run(%Optimus.ParseResult{args: %{file: file, contents: contents}, flags: %{once: true}}) do
    Application.ensure_all_started(:element)

    # TODO Interactions with this file are for testing purposes and should be replaced with use
    # instrctions in the future
    case Element.File.start_link(name: {:via, Registry, {:element, file}}) do
      {:ok, pid} ->
        Logger.info("Element.File started: #{inspect(pid)}")
        Element.File.put(pid, contents)
        Element.File.get(pid)

      {:error, reason} ->
        Logger.error("Failed to start Element.File: #{inspect(reason)}")
    end
  end

  # The run subcommand to execute as a service.
  defp run(%Optimus.ParseResult{args: %{file: file, contents: contents}}) do
    Application.ensure_all_started(:element)

    case DynamicSupervisor.start_child(
           Element.FileSupervisor,
           {Element.File, name: {:via, Registry, {:element, file}}}
         ) do
      {:ok, pid} ->
        Logger.info("Element.File started: #{inspect(pid)}")
        Element.File.put(pid, contents)
        Element.File.get(pid)

      {:error, reason} ->
        Logger.error("Failed to start Element.File: #{inspect(reason)}")
    end

    Process.sleep(:infinity)
  end
end
