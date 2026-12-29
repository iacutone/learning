defmodule Learning.Questions.ExplainTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias Learning.Questions.Math

  for grade <- ~w(kindergarten first second), skill <- Math.check_skills(grade), level <- 1..3 do
    test "#{grade} #{skill} level #{level} gets a picture that matches its answer" do
      for _ <- 1..100 do
        q = Math.generate(unquote(skill), unquote(grade), unquote(level))
        %{text: text, picture: picture} = q.explain

        assert picture, "no picture for: #{q.question}"
        assert text =~ to_string(shown(q)), "#{q.question} (#{q.answer}): #{text}"
        assert matches?(picture, q), "#{q.question} (#{q.answer}): #{inspect(picture)}"
        assert render_component(&LearningWeb.PictureComponents.picture/1, picture: picture) =~ "<"
      end
    end
  end

  # Shape names are worded differently, and amounts found by counting up have no ¢.
  defp shown(%{type: "shapes"}), do: ""
  defp shown(q), do: q.answer |> to_string() |> String.replace("¢", "")

  defp matches?({:line, min, max, from, to}, q) do
    from in min..max and to in min..max and
      to_string(q.answer) in Enum.map([to, abs(to - from)], &to_string/1)
  end

  defp matches?({:marks, min, max, numbers, answer}, q) do
    to_string(answer) == to_string(q.answer) and answer in numbers and
      Enum.all?(numbers, &(&1 in min..max))
  end

  defp matches?({:jumps, points}, q) do
    [first, last] = [hd(points), List.last(points)]
    number(q.answer) in [last, last - first]
  end

  defp matches?({:blocks, [a, b]}, q), do: a + b == number(q.answer)
  defp matches?({:blocks, [n]}, q), do: n == number(q.answer) or q.question =~ to_string(n)
  defp matches?({:coins, values}, q), do: Enum.sum(values) == number(q.answer)

  defp matches?({:clock, hour, minute}, q) do
    q.answer == "#{hour}:#{minute |> to_string() |> String.pad_leading(2, "0")}"
  end

  defp matches?({kind, _}, _q), do: kind in [:shape, :emoji]

  defp number(answer), do: answer |> to_string() |> String.replace("¢", "") |> String.to_integer()
end
