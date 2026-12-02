defmodule Lights.PNG do
  alias Lights.Scene

  @w Scene.width()
  @h Scene.height()
  @n Scene.frame_count()

  @doc "Saves a PNG with a grey gap between frames."
  def preview(path, scale) do
    gap = max(div(scale, 4), 1)
    frames = for k <- 0..(@n - 1), do: Scene.flat(k)
    grey = :binary.copy(<<0x88, 0x88, 0x88>>, gap)

    rows =
      Enum.flat_map(0..(@h - 1), fn y ->
        row =
          frames
          |> Enum.map(fn image ->
            for x <- 0..(@w - 1), into: <<>>, do: :binary.copy(rgb(image[{x, y}]), scale)
          end)
          |> Enum.intersperse(grey)
          |> IO.iodata_to_binary()

        List.duplicate(row, scale)
      end)

    File.write!(path, png((@w * scale + gap) * @n - gap, @h * scale, rows))
  end

  # If a pink pixel shows up in the preview, nothing painted that spot.
  defp rgb(nil), do: rgb("#f0f")
  defp rgb("#" <> hex) do
    for <<digit <- hex>>, into: <<>>, do: <<String.to_integer(<<digit>>, 16) * 17>>
  end

  defp png(width, height, rows) do
    pixels = for row <- rows, into: <<>>, do: <<0, row::binary>>

    [
      <<0x89, "PNG\r\n", 0x1A, "\n">>,
      chunk("IHDR", <<width::32, height::32, 8, 2, 0, 0, 0>>),
      chunk("IDAT", :zlib.compress(pixels)),
      chunk("IEND", <<>>)
    ]
  end

  defp chunk(type, data) do
    [<<byte_size(data)::32>>, type, data, <<:erlang.crc32([type, data])::32>>]
  end
end
