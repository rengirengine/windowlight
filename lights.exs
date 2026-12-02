Code.require_file("lib/lights/scene.ex", __DIR__)
Code.require_file("lib/lights/svg.ex", __DIR__)
Code.require_file("lib/lights/png.ex", __DIR__)

defmodule Lights do
  @moduledoc """
  The blog's light switch shows a house at five times of day.
  The stylesheet uses all five drawings in one strip.
  """

  def main([]), do: IO.puts("  --icon-lights: url(\"data:image/svg+xml,#{svg()}\");")
  def main([path]), do: preview(path, 8)
  def main([path, scale | _]), do: preview(path, String.to_integer(scale))

  defdelegate layers(k), to: Lights.Scene
  defdelegate svg(), to: Lights.SVG
  defdelegate preview(path, scale), to: Lights.PNG
end

Lights.main(System.argv())
