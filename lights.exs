Code.require_file("lib/lights/scene.ex", __DIR__)
Code.require_file("lib/lights/svg.ex", __DIR__)
Code.require_file("lib/lights/png.ex", __DIR__)

defmodule Lights do
  @moduledoc """
  Pixel art for the day/night switch on the blog: a house on a hill, drawn
  at five times of day and stored as one horizontal strip of frames.

      elixir lights.exs                    # prints the --icon-lights line for style.css
      elixir lights.exs preview.png [8]    # writes an enlarged PNG of all frames

  With no arguments the strip is printed as an SVG data URI, ready to replace
  the `--icon-lights` declaration in the stylesheet.
  """

  def main([]), do: IO.puts("  --icon-lights: url(\"data:image/svg+xml,#{svg()}\");")
  def main([path]), do: preview(path, 8)
  def main([path, scale | _]), do: preview(path, String.to_integer(scale))

  defdelegate layers(k), to: Lights.Scene
  defdelegate svg(), to: Lights.SVG
  defdelegate preview(path, scale), to: Lights.PNG
end

Lights.main(System.argv())
