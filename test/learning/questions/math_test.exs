defmodule Learning.Questions.MathTest do
  use ExUnit.Case, async: true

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
      expected = if q.question =~ "Which sign", do: 3, else: 4

      assert length(q.options) == expected, inspect(q)
      assert Enum.uniq(q.options) == q.options, inspect(q)
      assert Enum.count(q.options, &(&1 == q.answer)) == 1, inspect(q)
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

    unsolved = MapSet.new(~w(shapes measurement))
    all = @grades |> Enum.flat_map(&Math.skills/1) |> MapSet.new()
    assert MapSet.equal?(checked, MapSet.difference(all, unsolved))
  end

  test "addition and subtraction stay within the grade's range" do
    limits = %{"kindergarten" => 10, "first" => 98, "second" => 99}

    for {grade, limit} <- limits, skill <- ~w(addition subtraction), level <- 1..3, _ <- 1..200 do
      q = Math.generate(skill, grade, level)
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

      assert set |> Enum.uniq_by(&Math.key/1) |> length() == 10
    end
  end

  test "the check covers five skills in every grade" do
    for grade <- @grades, do: assert(length(Math.check_skills(grade)) == 5)
  end

  defp ints(text),
    do: ~r/\d+/ |> Regex.scan(text) |> List.flatten() |> Enum.map(&String.to_integer/1)

  defp solve(%{type: type}) when type in ~w(shapes measurement), do: nil

  defp solve(%{type: type, question: text, options: options} = q) do
    n = ints(text)

    result =
      cond do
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

        type == "place_value" and text =~ "more than" ->
          List.last(n) + 10

        type == "place_value" and text =~ "less than" ->
          List.last(n) - 10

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

        type == "money" ->
          "#{money(text, n)}¢"

        type == "skip_counting" ->
          List.last(n) + Enum.at(n, 1) - hd(n)

        type == "equal_groups" ->
          Enum.product(n)

        text =~ "even" ->
          Enum.find(options, &(rem(String.to_integer(&1), 2) == 0))

        text =~ "odd" ->
          Enum.find(options, &(rem(String.to_integer(&1), 2) == 1))
      end

    to_string(result)
  end

  defp digit_value([digit, n]) do
    place = n |> Integer.digits() |> Enum.reverse() |> Enum.find_index(&(&1 == digit))
    digit * 10 ** place
  end

  defp clock_time(%{clock: {hour, minute}}),
    do: Calendar.strftime(Time.new!(rem(hour, 12), minute, 0), "%-I:%M")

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
