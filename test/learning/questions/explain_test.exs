defmodule Learning.Questions.ExplainTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias Learning.Questions.Math

  for grade <- ~w(kindergarten first second), skill <- Math.skills(grade), level <- 1..3 do
    test "#{grade} #{skill} level #{level} gets a picture that matches its answer" do
      for _ <- 1..100 do
        q = Math.generate(unquote(skill), unquote(grade), unquote(level))
        %{text: text, picture: picture} = q.explain

        assert picture, "no picture for: #{q.question}"

        assert String.downcase(text) =~ String.downcase(shown(q)),
               "#{q.question} (#{q.answer}): #{text}"

        assert matches?(picture, q), "#{q.question} (#{q.answer}): #{inspect(picture)}"

        options = Map.values(q[:option_pictures] || %{})
        assert options == [] or length(options) == 4

        for picture <- [picture, q[:picture] | options], picture != nil do
          assert render_component(&LearningWeb.PictureComponents.picture/1, picture: picture) =~
                   "<"
        end
      end
    end
  end

  # Shape names are worded differently, and amounts found by counting up have no ¢.
  defp shown(%{type: "shapes"}), do: ""
  defp shown(q), do: q.answer |> to_string() |> String.replace("¢", "")

  # "7 + 5 = 12" is explained by landing on 12
  defp matches?(picture, %{question: "Which one is true?"} = q) do
    [_, total] = String.split(q.answer, " = ")
    matches?(picture, %{q | question: "", answer: total})
  end

  defp matches?(picture, %{question: "Which equation is false?"} = q) do
    sum = q.answer |> String.split(" = ") |> Enum.find(&(&1 =~ "+"))
    matches?(picture, %{q | question: "", answer: total(sum)})
  end

  defp matches?({:line, _, _, _, to}, %{question: "Pick all the ways to make " <> total}),
    do: "#{to}." == total

  defp matches?({:line, _, _, from, to}, %{question: "Pick all the addition facts" <> rest}),
    do: rest =~ " #{to} - #{from} = ?"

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

  defp matches?({:blocks, [a, b]}, %{question: "Which sign" <> _} = q),
    do: q.answer == if(a > b, do: ">", else: "<")

  defp matches?({:blocks, [a, b]}, q), do: a + b == number(q.answer)

  defp matches?({:traded, tens, ones}, q),
    do: q.answer =~ "#{ones} ones" and q.question =~ "show #{tens * 10 + ones} is"

  defp matches?({:made, shape, pieces}, q),
    do: q.answer == pieces and q.picture == {:made, shape, nil}

  defp matches?({:blocks, [n]}, %{question: "One way" <> rest}), do: rest =~ " #{n} is"
  defp matches?({:blocks, [n]}, q), do: n == number(q.answer) or q.question =~ to_string(n)

  defp matches?({:coins, values}, %{question: "How many" <> _} = q),
    do: Enum.sum(values) == 100 and length(values) == number(q.answer)

  defp matches?({:coins, [value]}, %{question: "Which coin" <> rest}),
    do: rest =~ " #{value}¢"

  defp matches?({:coins, values}, q), do: Enum.sum(values) == number(q.answer)

  defp matches?({:order, [a, b], nil}, %{question: "Which sign" <> _} = q),
    do: a < b and q.question =~ to_string(a) and q.question =~ to_string(b)

  defp matches?({:order, sorted, nil}, q), do: q.answer == Enum.join(sorted, ", ")

  defp matches?({:order, sorted, answer}, q),
    do: answer in sorted and to_string(answer) == q.answer and sorted == Enum.sort(sorted)

  defp matches?({:pencils, rows, answer}, q),
    do: q.answer == answer and {:pencils, rows, nil} == q.picture

  defp matches?({:ruler, length, unit, answer}, q),
    do: number(q.answer) == answer and {:ruler, length, unit, nil} == q.picture

  defp matches?({:tally, _}, q), do: q.picture == q.explain.picture
  defp matches?({:bar_graph, _}, q), do: q.picture == q.explain.picture
  defp matches?({:objects, emoji, n, true}, q), do: q.picture == {:objects, emoji, n, false}
  defp matches?({:line_up, line, _}, q), do: q.picture == {:line_up, line, nil}
  defp matches?({:cubes, n, true}, q), do: n == number(q.answer)
  defp matches?({:perimeter, _, _} = picture, q), do: q.picture == picture
  defp matches?({:groups, _, groups, size}, q), do: groups * size == number(q.answer)
  defp matches?({:pairs, n}, q), do: n == number(q.answer)
  defp matches?({:symmetry, shape}, q), do: q.question =~ shape
  defp matches?({:pictograph, _, _}, q), do: q.picture == q.explain.picture

  defp matches?({:parts, shape, parts, _}, _q),
    do: shape in ~w(circle rectangle) and parts in 2..4

  defp matches?({:clock, hour, minute}, q) do
    q.answer == "#{hour}:#{minute |> to_string() |> String.pad_leading(2, "0")}"
  end

  defp matches?({kind, _}, _q), do: kind in [:shape, :emoji]

  defp total(sum), do: sum |> String.split(" + ") |> Enum.map(&String.to_integer/1) |> Enum.sum()

  defp number(answer), do: answer |> to_string() |> String.replace("¢", "") |> String.to_integer()
end
