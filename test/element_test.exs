defmodule ElementCLITest do
  use ExUnit.Case, async: true
  import ExUnit.CaptureIO
  # import ExUnit.CaptureLog
  doctest Element.CLI

  test "element --help" do
    assert capture_io(fn ->
             assert Element.CLI.parse(["--help"])
           end) =~ "USAGE:"
  end

  test "element invalid" do
    capture_io(fn ->
      assert :error = Element.CLI.parse(["invalid"])
    end)
  end

  # test "cli run command starts an agent" do
  #   # Since run/1 is hardcoded to "example.txt",
  #   # we create that file first.
  #   File.write!("example.txt", "init")
  #   on_exit(fn -> File.rm("example.txt") end)
  #
  #   # We call main. Note: Application is already started by Mix.
  #   # We expect it to output "Started File agent for 'example.txt'"
  #   # We can capture IO.puts if needed, but let's just check the Registry.
  #
  #   Element.CLI.main(["run"])
  #
  #   name = {:via, Registry, {Element.File, "example.txt"}}
  #   assert {:pid, _} = Registry.lookup(Element.File, name)
  # end
end
