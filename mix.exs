defmodule Element.MixProject do
  use Mix.Project

  def project do
    [
      app: :element,
      deps: deps(),
      elixir: "~> 1.18",
      escript: escript(),
      start_permanent: Mix.env() == :prod,
      version: "0.1.0"
    ]
  end

  def application do
    [
      env: [],
      extra_applications: [:logger],
      mod: {Element, []}
    ]
  end

  defp deps do
    [
      {:file_system, "~> 1.0"},
      {:optimus, "~> 0.6.0"}
    ]
  end

  defp escript do
    [
      main_module: Element.CLI,
      path: "bin/element"
    ]
  end
end
