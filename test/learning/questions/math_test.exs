defmodule Learning.Questions.MathTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest, only: [render_component: 2]

  alias Learning.Questions
  alias Learning.Questions.Math

  @grades ~w(kindergarten first second)

  # Many samples of every skill at every level
  defp samples(count) do
    for grade <- @grades, skill <- Math.skills(grade), level <- 1..3, _ <- 1..count do
      Math.generate(skill, grade, level)
    end
  end

  test "every question is well formed" do
    for q <- samples(200) do
      expected = if q.question =~ ~r/Which (sign|pencil)/, do: 3, else: 4

      assert length(q.options) == expected, inspect(q)
      assert Enum.uniq(q.options) == q.options, inspect(q)
      assert Enum.count(Questions.possible_answers(q), &(&1 == q.answer)) == 1, inspect(q)
      assert q.hint != ""
      refute Map.has_key?(q.mistakes, q.answer)
      assert Enum.all?(Map.keys(q.mistakes), &(&1 in q.options))
      refute Enum.any?(q.options, &String.starts_with?(&1, "-")), inspect(q)
    end
  end

  test "every mistake has a description for parents" do
    for q <- samples(100), mistake <- Map.values(q.mistakes) do
      assert LearningWeb.PracticeComponents.mistake_label(mistake), mistake
    end
  end

  # Works the answers out again from the question's own words.
  test "answers are right" do
    checked =
      for q <- samples(200), expected = solve(q), reduce: MapSet.new() do
        kinds ->
          assert q.answer == expected, inspect(q)
          MapSet.put(kinds, q.type)
      end

    unsolved = MapSet.new(~w(shapes fractions))
    all = @grades |> Enum.flat_map(&Math.skills/1) |> MapSet.new()
    assert MapSet.equal?(checked, MapSet.difference(all, unsolved))
  end

  test "addition and subtraction stay within the grade's range" do
    limits = %{"kindergarten" => 10, "first" => 98, "second" => 999}

    for {grade, limit} <- limits,
        skill <- ~w(addition subtraction),
        level <- 1..3,
        _ <- 1..200,
        q = Math.generate(skill, grade, level),
        !q[:multiple] do
      assert Enum.all?(ints(q.question), &(&1 <= limit)), inspect(q)
      assert String.to_integer(q.answer) in 0..limit, inspect(q)
    end
  end

  test "common mistakes are offered as wrong answers" do
    for _ <- 1..100 do
      q = Math.generate("addition", "second", 2)
      forgot = to_string(String.to_integer(q.answer) - 10)
      assert q.mistakes[forgot] == "forgot_to_carry"
    end
  end

  test "new_question avoids questions already seen" do
    seen =
      Enum.reduce(1..5, [], fn _, seen ->
        [Math.key(Math.new_question("shapes", "kindergarten", 2, seen)) | seen]
      end)

    assert length(Enum.uniq(seen)) == 5
  end

  test "practice sets have different questions" do
    for grade <- @grades, _ <- 1..50 do
      set = Math.practice_set(grade, 10)
      assert length(set) == 10

      refute Enum.any?(set, &(&1[:multiple] || &1[:option_pictures]))
      assert set |> Enum.uniq_by(&Math.key/1) |> length() == 10
    end
  end

  test "every check covers every skill in as many questions as Star" do
    for grade <- @grades do
      plan = Math.check_plan(grade)
      assert length(plan) == 34
      assert plan |> Enum.uniq() |> Enum.sort() == grade |> Math.skills() |> Enum.sort()
      assert plan |> Enum.frequencies() |> Map.values() |> Enum.uniq() |> Enum.sort() == [2, 4]
    end
  end

  test "shapes with counted sides are drawn with that many corners" do
    for {shape, count} <- [{"triangle", 3}, {"pentagon", 5}, {"hexagon", 6}, {"octagon", 8}] do
      html =
        render_component(&LearningWeb.PictureComponents.picture/1,
          picture: {:shape, shape}
        )

      assert html |> String.split("<circle") |> length() == count + 1
    end
  end

  test "first grade shapes stay within Florida's list" do
    for level <- 1..3, _ <- 1..200 do
      q = Math.generate("shapes", "first", level)
      refute Enum.join([q.question | q.options], " ") =~ ~r/pentagon|octagon/i, inspect(q)
    end
  end

  test "fraction questions match their pictures" do
    names = %{2 => "One half", 3 => "One third", 4 => "One fourth"}

    for grade <- ~w(first second), level <- 1..3, _ <- 1..200 do
      q = Math.generate("fractions", grade, level)

      case q do
        %{option_pictures: pictures} ->
          {parts, _} = Integer.parse(q.answer)
          word = %{2 => "halves", 3 => "thirds", 4 => "fourths"}[parts]
          assert q.question =~ word
          assert [q.answer] == for({option, {:parts, _, ^parts, 0}} <- pictures, do: option)

        %{picture: {:parts, shape, parts, _}} ->
          assert q.question =~ shape
          assert q.answer in [names[parts], to_string(parts)], inspect(q)

        %{question: question} ->
          cond do
            question =~ "half of it" -> assert q.answer == "2"
            question =~ "halves" -> assert q.answer == "2"
            question =~ "fourths" -> assert q.answer == "4"
            question =~ "thirds" -> assert q.answer == "3"
            question =~ "Three friends" -> assert q.answer == "One third"
            question =~ "Two friends" -> assert q.answer == "One half"
            question =~ "Four friends" -> assert q.answer == "One fourth"
            question =~ "biggest" -> assert q.answer == "One half"
          end
      end
    end
  end

  defp ints(text),
    do: ~r/\d+/ |> Regex.scan(text) |> List.flatten() |> Enum.map(&String.to_integer/1)

  defp solve(%{type: type}) when type in ~w(shapes fractions), do: nil

  defp solve(%{question: "Pick all the ways to make " <> rest} = q) do
    [n] = ints(rest)
    pick_all(q, &(total(&1) == n))
  end

  defp solve(%{question: "Pick all the addition facts" <> rest} = q) do
    [total, a] = ints(rest)
    pick_all(q, &(&1 |> String.replace("?", to_string(total - a)) |> true?()))
  end

  defp solve(%{question: "Which equation is false?"} = q) do
    assert [answer] = Enum.reject(q.options, &true?/1)
    answer
  end

  defp solve(%{question: "One way to show " <> rest} = q) do
    values = %{"hundred" => 100, "ten" => 10, "one" => 1}

    value = fn option ->
      for [_, n, place] <- Regex.scan(~r/(\d+) (hundred|ten|one)/, option), reduce: 0 do
        sum -> sum + String.to_integer(n) * values[place]
      end
    end

    assert [answer] = Enum.filter(q.options, &(value.(&1) == hd(ints(rest))))
    refute rest =~ answer
    answer
  end

  defp solve(%{type: "measurement", picture: {:cubes, n, false}}), do: to_string(n)
  defp solve(%{type: "measurement", level: 2}), do: nil

  defp solve(%{type: type, question: text, options: options} = q) do
    n = ints(text)

    result =
      cond do
        type == "counting" and text =~ "next" ->
          List.last(n) + Enum.at(n, 1) - hd(n)

        type == "missing_numbers" and text =~ "how many more" ->
          List.last(n) - hd(n)

        type == "missing_numbers" and text =~ "true" ->
          [_] = Enum.filter(options, &true?/1)
          Enum.find(options, &true?/1)

        type == "missing_numbers" ->
          Enum.find(options, &(text |> String.replace(~r/(^|(?<= ))\?/, &1) |> true?()))

        type == "length" and text =~ "ribbon" ->
          hd(n) - List.last(n)

        type == "counting_objects" ->
          {:objects, _, count, false} = q.picture
          count

        type == "positions" ->
          position(text, elem(q.picture, 1))

        type == "place_value" and text =~ "and how many more" ->
          hd(n) - 10

        type == "place_value" and text =~ "10 and" ->
          Enum.sum(n)

        type == "place_value" and text =~ "10 + ?" ->
          hd(n) - 10

        type == "place_value" and text =~ "+" ->
          Enum.sum(n)

        type == "place_value" and text =~ "Round" ->
          round(hd(n) / 10) * 10

        type == "place_value" and text =~ "more than" ->
          Enum.sum(n)

        type == "place_value" and text =~ "less than" ->
          List.last(n) - hd(n)

        type == "word_problems" and text =~ "wants" ->
          List.last(n) - hd(n)

        text =~ "perimeter" ->
          {:perimeter, long, short} = q.picture
          long + short + long + short

        text =~ "Which pencil" ->
          {:pencils, rows, nil} = q.picture
          pick = if text =~ "longest", do: &Enum.max_by/2, else: &Enum.min_by/2
          rows |> pick.(&elem(&1, 1)) |> elem(0)

        type == "length" ->
          {:ruler, length, unit, nil} = q.picture
          assert text =~ unit
          round(length)

        type == "data" ->
          chart_answer(text, elem(q.picture, tuple_size(q.picture) - 1))

        type == "comparing" and text =~ "Which list" ->
          n = Enum.map(options, &ints/1)
          n |> Enum.find(&(&1 == Enum.sort(&1))) |> Enum.join(", ")

        type == "counting" and text =~ "after" ->
          hd(n) + 1

        type == "counting" and text =~ "before" ->
          hd(n) - 1

        type == "counting" ->
          Enum.at(n, 1) + 1

        text =~ "Which sign" ->
          if(hd(n) > List.last(n), do: ">", else: "<")

        text =~ "greatest" ->
          Enum.max(n)

        text =~ "least" ->
          Enum.min(n)

        text =~ "more than" and type == "comparing" ->
          hd(n) + 1

        type == "addition" and text =~ "What is" ->
          Enum.sum(n)

        type == "addition" ->
          List.last(n) - hd(n)

        type == "subtraction" ->
          hd(n) - List.last(n)

        type == "place_value" and text =~ "How many tens" ->
          n |> hd() |> div(10)

        type == "place_value" and text =~ "Which number has" ->
          Integer.undigits(n)

        type == "place_value" ->
          digit_value(n)

        type == "word_problems" and text =~ "then gives" ->
          Enum.at(n, 0) + Enum.at(n, 1) - Enum.at(n, 2)

        type == "word_problems" and text =~ "gets" ->
          Enum.sum(n)

        type == "word_problems" ->
          hd(n) - List.last(n)

        type == "time" ->
          clock_time(q)

        type == "money" and text =~ "one dollar" ->
          div(100, coin_value(text))

        type == "money" and text =~ "Which coin" ->
          Enum.find(options, &(coin_value(&1) == hd(n)))

        type == "money" and is_map_key(q, :picture) ->
          "#{q.picture |> elem(1) |> Enum.sum()}¢"

        type == "money" ->
          "#{money(text, n)}¢"

        type == "equal_groups" and n != [] ->
          Enum.product(n)

        text =~ "even" ->
          Enum.find(options, &(rem(String.to_integer(&1), 2) == 0))

        text =~ "odd" ->
          Enum.find(options, &(rem(String.to_integer(&1), 2) == 1))
      end

    to_string(result)
  end

  defp pick_all(q, right?) do
    right = Enum.filter(q.options, right?)
    assert length(right) in 2..3
    Questions.join_answers(right)
  end

  # Whether an equation such as "8 + 3 = 5 + 6" is true
  defp true?(equation) do
    [left, right] = equation |> String.split("=") |> Enum.map(&total/1)
    left == right
  end

  defp total(side) do
    ~r/([+-]?) ?(\d+)/
    |> Regex.scan(side)
    |> Enum.map(fn [_, sign, n] -> String.to_integer(sign <> n) end)
    |> Enum.sum()
  end

  defp position(text, line) do
    animals = %{"dog" => "🐶", "cat" => "🐱", "rabbit" => "🐰", "frog" => "🐸", "pig" => "🐷"}
    positions = ~w(first second third fourth fifth)

    case Enum.find_index(positions, &(text =~ &1)) do
      nil ->
        {_, emoji} = Enum.find(animals, fn {name, _} -> text =~ name end)
        positions |> Enum.at(Enum.find_index(line, &(&1 == emoji))) |> String.capitalize()

      index ->
        {name, _} = Enum.find(animals, fn {_, emoji} -> emoji == Enum.at(line, index) end)
        String.capitalize(name)
    end
  end

  defp coin_value(text) do
    text = String.downcase(text)

    Enum.find_value([{"penny", 1}, {"nickel", 5}, {"dime", 10}, {"quarter", 25}], fn {coin, v} ->
      if text =~ coin, do: v
    end)
  end

  defp chart_answer(text, rows) do
    named = for {name, count} <- rows, text =~ name, do: {:binary.match(text, name), count}
    counts = named |> Enum.sort() |> Enum.map(&elem(&1, 1))

    cond do
      text =~ "in all" -> rows |> Enum.map(&elem(&1, 1)) |> Enum.sum()
      text =~ "How many more" -> hd(counts) - List.last(counts)
      text =~ "How many" -> hd(counts)
      text =~ "most" -> rows |> Enum.max_by(&elem(&1, 1)) |> elem(0) |> String.capitalize()
      text =~ "fewest" -> rows |> Enum.min_by(&elem(&1, 1)) |> elem(0) |> String.capitalize()
    end
  end

  defp digit_value([digit, n]) do
    place = n |> Integer.digits() |> Enum.reverse() |> Enum.find_index(&(&1 == digit))
    digit * 10 ** place
  end

  defp clock_time(%{clock: {hour, minute}}),
    do: Calendar.strftime(Time.new!(rem(hour, 12), minute, 0), "%-I:%M")

  defp clock_time(%{question: "Which clock time means quarter " <> rest}) do
    [word, hour] = rest |> String.trim_trailing("?") |> String.split(" ")
    minutes = if word == "past", do: 15, else: -15
    hour = hour |> String.to_integer() |> rem(12)
    hour |> Time.new!(0, 0) |> Time.add(minutes, :minute) |> Calendar.strftime("%-I:%M")
  end

  defp clock_time(%{question: "Which clock time means half past " <> hour}),
    do: "#{String.trim_trailing(hour, "?")}:30"

  defp money(text, n) do
    if text =~ "snack" do
      hd(n) - List.last(n)
    else
      values = %{"quarter" => 25, "dime" => 10, "nickel" => 5, "penn" => 1}

      for [_, count, coin] <- Regex.scan(~r/(\d+) (quarter|dime|nickel|penn)/, text), reduce: 0 do
        sum -> sum + String.to_integer(count) * values[coin]
      end
    end
  end
end
