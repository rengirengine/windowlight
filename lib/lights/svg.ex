defmodule Lights.SVG do
  alias Lights.Scene

  @w Scene.width()
  @h Scene.height()
  @n Scene.frame_count()

  @doc "The five frames share SVG paths wherever a layer uses the same colour."
  def svg do
    paths =
      0..(@n - 1)
      |> Enum.map(fn k -> Enum.map(Scene.layers(k), &shift(&1, k)) end)
      |> Enum.zip_with(&Enum.concat/1)
      |> Enum.flat_map(&layer_paths/1)

    doc =
      "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 #{@w * @n} #{@h}' " <>
        "shape-rendering='crispEdges'>#{Enum.join(paths)}</svg>"

    doc
    |> String.replace("#", "%23")
    |> String.replace("<", "%3C")
    |> String.replace(">", "%3E")
  end

  defp shift(layer, k) do
    for {x, y, c} = point <- layer, Scene.inside?(point), do: {x + k * @w, y, c}
  end

  defp layer_paths(points) do
    points
    |> runs()
    |> Enum.chunk_by(fn {_x, _y, _w, colour} -> colour end)
    |> Enum.map(fn [{_, _, _, colour} | _] = runs -> path(colour, runs) end)
  end

  defp runs(points) do
    points
    |> Enum.uniq()
    |> Enum.sort_by(fn {x, y, colour} -> {colour, y, x} end)
    |> Enum.reduce([], fn
      {x, y, colour}, [{x0, y, w, colour} | rest] when x0 + w == x -> [{x0, y, w + 1, colour} | rest]
      {x, y, colour}, runs -> [{x, y, 1, colour} | runs]
    end)
    |> Enum.reverse()
  end

  # In the SVG, rows of one colour can share a rectangle if their ends line up.
  defp rects(runs) do
    runs
    |> Enum.sort_by(fn {x, y, _w} -> {y, x} end)
    |> Enum.reduce(%{}, fn {x, y, w}, open ->
      case Map.pop(open, {x, w, y}) do
        {nil, open} -> Map.put(open, {x, w, y + 1}, {x, y, w, 1})
        {{x, top, w, h}, open} -> Map.put(open, {x, w, y + 1}, {x, top, w, h + 1})
      end
    end)
    |> Map.values()
  end

  defp path(colour, runs) do
    {moves, _last} =
      runs
      |> Enum.map(fn {x, y, w, _colour} -> {x, y, w} end)
      |> rects()
      |> Enum.sort_by(fn {x, y, _w, _h} -> {y, x} end)
      |> Enum.map_reduce(nil, fn
        {x, y, w, h}, nil -> {"M#{x} #{y}h#{w}v#{h}h-#{w}z", {x, y}}
        {x, y, w, h}, {px, py} -> {"m#{x - px} #{y - py}h#{w}v#{h}h-#{w}z", {x, y}}
      end)

    "<path fill='#{colour}' d='#{Enum.join(moves)}'/>"
  end
end
