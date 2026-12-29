defmodule Learning.Questions.Math do
  @moduledoc """
  Generates math questions for kindergarten to 2nd grade.

  Every skill has three levels within a grade: 1 is easier, 2 is about grade
  level and 3 is harder. Wrong answers come from common mistakes where possible,
  and `:mistakes` maps those options to the mistake behind them.

  Questions use the process's random state, so seeding `:rand` first makes them
  repeatable.

  Ranges follow Florida's B.E.S.T. math standards for each grade.
  """

  alias Learning.Questions.Explain

  @skills %{
    "kindergarten" =>
      ~w(counting comparing addition subtraction shapes skip_counting measurement),
    "first" =>
      ~w(addition subtraction place_value word_problems time comparing skip_counting shapes measurement),
    "second" =>
      ~w(addition subtraction place_value word_problems money time comparing skip_counting equal_groups even_odd shapes measurement)
  }

  @names ~w(Mia Sam Leo Ava Noah Zoe Eli Rosa)
  @things ~w(stickers marbles crayons books shells grapes)

  # {question, answer, wrong answers}
  @shapes %{
    1 => [
      {"Which shape is round with no corners?", "Circle", ~w(Square Triangle Rectangle)},
      {"Which shape has 3 sides?", "Triangle", ~w(Circle Square Rectangle)},
      {"Which shape has 4 sides that are all the same length?", "Square",
       ~w(Circle Triangle Rectangle)},
      {"Which shape does a slice of pizza look like?", "Triangle", ~w(Circle Square Rectangle)},
      {"Which shape does a door look like?", "Rectangle", ~w(Circle Triangle Sphere)}
    ],
    2 => [
      {"How many sides does a triangle have?", "3", ~w(2 4 5)},
      {"How many corners does a square have?", "4", ~w(2 3 5)},
      {"How many sides does a rectangle have?", "4", ~w(2 3 6)},
      {"How many corners does a circle have?", "0", ~w(1 2 4)},
      {"How many corners does a triangle have?", "3", ~w(0 2 4)}
    ],
    3 => [
      {"Which solid shape does a ball look like?", "Sphere", ~w(Cube Cone Cylinder)},
      {"Which solid shape does a number cube look like?", "Cube", ~w(Sphere Cone Cylinder)},
      {"Which solid shape does a party hat look like?", "Cone", ~w(Sphere Cube Cylinder)},
      {"Which solid shape does a can of soup look like?", "Cylinder", ~w(Sphere Cube Cone)},
      {"Which of these is a flat shape?", "Circle", ~w(Sphere Cube Cone)}
    ],
    4 => [
      {"How many faces does a cube have?", "6", ~w(4 8 12)},
      {"How many corners does a cube have?", "8", ~w(4 6 12)},
      {"How many sides does a pentagon have?", "5", ~w(4 6 8)},
      {"How many sides does an octagon have?", "8", ~w(5 6 7)},
      {"How many sides does a hexagon have?", "6", ~w(4 5 8)}
    ]
  }

  @measurement [
    {"Which tool tells you how long something is?", "Ruler", ~w(Scale Thermometer Clock)},
    {"Which tool tells you how heavy something is?", "Scale", ~w(Ruler Thermometer Clock)},
    {"Which tool tells you how hot or cold it is?", "Thermometer", ~w(Ruler Scale Clock)},
    {"Which of these is the longest?", "School bus", ["Pencil", "Bed", "Shoe"]},
    {"Which of these is the heaviest?", "Elephant", ["Cat", "Chair", "Feather"]}
  ]

  @doc "All skills for a grade. The first five are the ones the math check covers."
  def skills(grade), do: Map.fetch!(@skills, grade)

  @doc "The skills covered by the math check."
  def check_skills(grade), do: grade |> skills() |> Enum.take(5)

  @doc "Returns `count` different questions across a grade's skills."
  def practice_set(grade, count) do
    skills = grade |> skills() |> Enum.shuffle()

    skills
    |> Stream.cycle()
    |> Enum.take(count)
    |> Enum.reduce([], fn skill, questions ->
      [
        new_question(skill, grade, Enum.random(1..3), Enum.map(questions, &key/1))
        | questions
      ]
    end)
    |> Enum.shuffle()
  end

  @doc "Generates a question that isn't in `seen`, unless there are none left."
  def new_question(skill, grade, level, seen) do
    questions = Enum.map(1..40, fn _ -> generate(skill, grade, level) end)
    Enum.find(questions, hd(questions), &(key(&1) not in seen))
  end

  @doc "Identifies a question. Clock questions share their wording, so the answer counts too."
  def key(question), do: {question.question, question.answer}

  @doc "Generates one question."
  def generate(skill, grade, level) when level in 1..3 do
    skill
    |> build(grade, level)
    |> Map.merge(%{type: skill, level: level})
    |> with_explanation()
  end

  defp with_explanation(%{explain: %{}} = question), do: question
  defp with_explanation(q), do: Map.put(q, :explain, %{text: q.hint, picture: nil})

  defp explain(question, explanation), do: Map.put(question, :explain, explanation)

  # Counting

  defp build("counting", _grade, 1) do
    n = Enum.random(1..9)
    count_after(n)
  end

  defp build("counting", _grade, 2) do
    n = Enum.random(5..19)

    case Enum.random([:before, :missing]) do
      :before ->
        numbers(
          "What number comes just before #{n}?",
          n - 1,
          [{n + 1, "wrong_direction"}, {n - 2, "counting_slip"}],
          "Count up to #{n}. What did you say just before it?"
        )
        |> explain(Explain.step(n, n - 1))

      :missing ->
        numbers(
          "What number is missing? #{n - 2}, #{n - 1}, __, #{n + 1}",
          n,
          [{n + 2, "counting_slip"}, {n - 3, "wrong_direction"}],
          "Start at #{n - 2} and count."
        )
        |> explain(Explain.step(n - 1, n))
    end
  end

  # Crossing into the next ten, such as 29 to 30
  defp build("counting", _grade, 3), do: count_after(Enum.random(2..9) * 10 - 1)

  # Comparing

  defp build("comparing", "kindergarten", 1), do: extreme(Enum.take_random(1..10, 4), "greatest")

  defp build("comparing", "kindergarten", 2),
    do: extreme(Enum.take_random(5..20, 4), Enum.random(["greatest", "least"]))

  defp build("comparing", "kindergarten", 3) do
    n = Enum.random(4..18)

    numbers(
      "Which number is more than #{n - 1} but less than #{n + 1}?",
      n,
      [{n - 2, "wrong_direction"}, {n + 2, "wrong_direction"}, {n - 3, "wrong_direction"}],
      "Count up from #{n - 1}."
    )
    |> explain(Explain.between(n))
  end

  defp build("comparing", "first", 1) do
    tens = Enum.take_random(1..9, 4)
    extreme(Enum.map(tens, &(&1 * 10 + Enum.random(0..9))), "greatest")
  end

  defp build("comparing", "first", 2), do: similar_two_digit()
  defp build("comparing", "first", 3), do: symbol(11..99)
  defp build("comparing", "second", 1), do: similar_two_digit()

  defp build("comparing", "second", 2) do
    [a, b, c] = 1..9 |> Enum.take_random(3) |> Enum.sort(:desc)

    extreme(
      [digits(a, b, c), digits(a, c, b), digits(b, a, c), digits(c, a, b)],
      Enum.random(["greatest", "least"])
    )
  end

  defp build("comparing", "second", 3), do: symbol(101..999)

  # Addition

  defp build("addition", "kindergarten", 1), do: small_sum(2..5)
  defp build("addition", "kindergarten", 2), do: small_sum(6..10)

  defp build("addition", "kindergarten", 3) do
    sum = Enum.random(5..10)
    missing_addend(Enum.random(1..(sum - 1)), sum, [])
  end

  defp build("addition", "first", 1), do: small_sum(6..10)

  defp build("addition", "first", 2) do
    {a, b} = pair_over_ten()
    add(a, b, near(a + b), "Make 10 first, then add what is left.")
  end

  defp build("addition", "first", 3) do
    {ones, b} = pair_over_ten()
    a = Enum.random(1..8) * 10 + ones

    add(
      a,
      b,
      [{a + b - 10, "forgot_to_carry"} | near(a + b)],
      "Add the ones first. Do they make a new ten?"
    )
  end

  defp build("addition", "second", 1) do
    {a, b} = pair_without_carry()
    add(a, b, [{a + b + 10, nil}, {a + b + 1, "counting_slip"}], "Add the ones, then the tens.")
  end

  defp build("addition", "second", 2) do
    {a, b} = pair_with_carry()

    add(
      a,
      b,
      [{a + b - 10, "forgot_to_carry"}, {a + b + 10, nil}, {a + b - 1, "counting_slip"}],
      "Add the ones first. Carry the new ten."
    )
  end

  defp build("addition", "second", 3) do
    {a, b} = pair_with_carry()
    missing_addend(a, a + b, [{b + 10, "forgot_to_borrow"}])
  end

  # Subtraction

  defp build("subtraction", "kindergarten", 1), do: small_difference(2..5)
  defp build("subtraction", "kindergarten", 2), do: small_difference(6..10)

  defp build("subtraction", "kindergarten", 3) do
    a = Enum.random(5..10)
    missing_subtrahend(a, Enum.random(1..(a - 1)), [])
  end

  defp build("subtraction", "first", 1), do: small_difference(6..10)

  defp build("subtraction", "first", 2) do
    {a, b} = pair_over_ten()
    subtract(a + b, a, near(b), "Go back to 10 first, then take away the rest.")
  end

  defp build("subtraction", "first", 3) do
    ones = Enum.random(0..8)
    tens = Enum.random(2..9) * 10
    b = Enum.random((ones + 1)..9)
    answer = tens + ones - b

    subtract(
      tens + ones,
      b,
      [
        {answer + 10, "forgot_to_borrow"},
        {tens + b - ones, "flipped_digits"},
        {answer - 1, "counting_slip"}
      ],
      "Go back to #{tens} first, then take away the rest."
    )
  end

  defp build("subtraction", "second", 1) do
    {a, b} = pair_without_carry()

    subtract(
      a + b,
      a,
      [{b + 10, nil}, {b + 1, "counting_slip"}],
      "Subtract the ones, then the tens."
    )
  end

  defp build("subtraction", "second", 2) do
    {a, b} = pair_with_carry()
    total = a + b

    subtract(
      total,
      a,
      [
        {b + 10, "forgot_to_borrow"},
        {(div(total, 10) - div(a, 10)) * 10 + rem(a, 10) - rem(total, 10), "flipped_digits"},
        {b - 1, "counting_slip"}
      ],
      "There aren't enough ones, so borrow a ten."
    )
  end

  defp build("subtraction", "second", 3) do
    {a, b} = pair_with_carry()
    missing_subtrahend(a + b, a, [{b + 10, "forgot_to_borrow"}])
  end

  # Place value

  defp build("place_value", "first", 1) do
    [tens, ones] = Enum.take_random(1..9, 2)
    n = tens * 10 + ones

    numbers(
      "How many tens are in #{n}?",
      tens,
      [{ones, "wrong_place"}, {n, "wrong_place"}, {tens + ones, nil}],
      "The tens digit comes first."
    )
    |> explain(
      Explain.blocks("Each tall block is one ten. Count them: #{count(tens, "ten")}.", [n])
    )
  end

  defp build("place_value", "first", 2) do
    [tens, ones] = Enum.take_random(1..9, 2)

    numbers(
      "Which number has #{count(tens, "ten")} and #{count(ones, "one")}?",
      tens * 10 + ones,
      [{ones * 10 + tens, "wrong_place"}, {tens + ones, nil}, {tens * 100 + ones, "wrong_place"}],
      "Count the tens first: #{Enum.map_join(1..tens, ", ", &(&1 * 10))}."
    )
    |> explain(
      Explain.blocks(
        "#{count(tens, "ten")} make #{tens * 10}. Add #{count(ones, "one")}: #{tens * 10 + ones}.",
        [tens * 10 + ones]
      )
    )
  end

  defp build("place_value", "first", 3) do
    n = Enum.random(21..79)
    {word, step} = Enum.random([{"more", 10}, {"less", -10}])

    numbers(
      "What is 10 #{word} than #{n}?",
      n + step,
      [
        {n + div(step, 10), "wrong_place"},
        {n - step, "wrong_direction"},
        {n - div(step, 10), "wrong_place"}
      ],
      "Only the tens digit changes."
    )
    |> explain(
      Explain.blocks(
        "#{n} has #{count(div(n, 10), "ten")}. Ten #{word} means #{count(div(n + step, 10), "ten")}. " <>
          "The ones stay the same: #{n + step}.",
        [n + step]
      )
    )
  end

  defp build("place_value", "second", 1) do
    [a, b, c] = Enum.take_random(1..9, 3)
    {digit, place} = Enum.random([{a, 100}, {b, 10}, {c, 1}])

    wrong = for p <- [1, 10, 100, 1000], p != place, do: {digit * p, "wrong_place"}

    numbers(
      "What is the value of the #{digit} in #{digits(a, b, c)}?",
      digit * place,
      wrong,
      "Is the #{digit} in the hundreds, tens or ones place?"
    )
    |> explain(
      Explain.blocks(
        "The #{digit} means #{count(digit, place_name(place))}. That's #{digit * place}.",
        [digits(a, b, c)]
      )
    )
  end

  defp build("place_value", "second", 2) do
    [a, c] = Enum.take_random(1..9, 2)
    b = Enum.random(Enum.to_list(0..9) -- [a, c])

    numbers(
      "Which number has #{count(a, "hundred")}, #{count(b, "ten")} and #{count(c, "one")}?",
      digits(a, b, c),
      [
        {digits(a, c, b), "wrong_place"},
        {digits(c, b, a), "wrong_place"},
        {digits(b, a, c), "wrong_place"}
      ],
      "Write the hundreds, then the tens, then the ones."
    )
    |> explain(
      Explain.blocks(
        "#{count(a, "hundred")} make #{a * 100}, #{count(b, "ten")} make #{b * 10}, and #{count(c, "one")} make #{c}. That's #{digits(a, b, c)}.",
        [digits(a, b, c)]
      )
    )
  end

  # Crossing a hundred, such as 10 more than 295
  defp build("place_value", "second", 3) do
    hundreds = Enum.random(2..8) * 100
    ones = Enum.random(0..9)

    case Enum.random(["more", "less"]) do
      "more" ->
        n = hundreds + 90 + ones

        numbers(
          "What is 10 more than #{n}?",
          n + 10,
          [{n - 90, "forgot_to_carry"}, {n + 1, "wrong_place"}, {n + 100, "wrong_place"}],
          "9 tens and 1 more ten make a new hundred."
        )
        |> explain(
          Explain.blocks(
            "9 tens and 1 more ten make 10 tens. Trade them for 1 hundred: #{n + 10}.",
            [n, 10]
          )
        )

      "less" ->
        n = hundreds + ones

        numbers(
          "What is 10 less than #{n}?",
          n - 10,
          [{n + 90, "forgot_to_borrow"}, {n - 1, "wrong_place"}, {n - 100, "wrong_place"}],
          "There are no tens to take away, so borrow from the hundreds."
        )
        |> explain(
          Explain.blocks(
            "Trade 1 hundred for 10 tens. Take 1 ten away and 9 tens are left: #{n - 10}.",
            [n - 10]
          )
        )
    end
  end

  # Word problems

  defp build("word_problems", "first", 1), do: story(Enum.random(3..6), Enum.random(2..4))

  defp build("word_problems", "first", 2) do
    {a, b} = pair_over_ten()
    story(a, b)
  end

  defp build("word_problems", "first", 3) do
    {a, b} = pair_over_ten()
    [name, other] = Enum.take_random(@names, 2)
    thing = Enum.random(@things)

    numbers(
      "#{name} has #{a + b} #{thing}. #{other} has #{a} #{thing}. How many more #{thing} does #{name} have than #{other}?",
      b,
      [{a + b + a, "wrong_operation"}, {a + b, nil}, {b + 1, "counting_slip"}],
      "\"How many more\" asks for the difference. Subtract."
    )
    |> explain(Explain.count_up(a, a + b))
  end

  defp build("word_problems", "second", 1) do
    {a, b} = pair_without_carry()
    story(a, b)
  end

  defp build("word_problems", "second", 2) do
    {a, b} = pair_with_carry()
    story(a, b)
  end

  defp build("word_problems", "second", 3) do
    a = Enum.random(20..50)
    b = Enum.random(10..30)
    c = Enum.random(5..15)
    name = Enum.random(@names)
    thing = Enum.random(@things)

    numbers(
      "#{name} has #{a} #{thing}. #{name} gets #{b} more, then gives away #{c}. How many #{thing} does #{name} have now?",
      a + b - c,
      [{a + b, "skipped_step"}, {a + b + c, "wrong_operation"}, {a + b - c + 10, nil}],
      "There are two steps. Add first, then subtract."
    )
    |> explain(Explain.two_steps(a, b, c))
  end

  # Time

  defp build("time", "first", 1) do
    hour = Enum.random(1..12)

    clock(hour, 0, [
      {time(12, hour * 5), "mixed_up_hands"},
      {time(hour + 1, 0), nil},
      {time(hour, 30), nil},
      {time(hour + 2, 0), nil}
    ])
  end

  defp build("time", "first", 2), do: half_past()

  defp build("time", "first", 3) do
    hour = Enum.random(1..12)

    choices(
      "Which clock time means half past #{hour}?",
      time(hour, 30),
      [
        {time(hour + 1, 30), "wrong_hour"},
        {time(6, hour * 5), "mixed_up_hands"},
        {time(hour, 0), nil},
        {time(hour, 15), nil}
      ],
      "Half an hour is 30 minutes."
    )
    |> explain(Explain.clock(hour, 30))
  end

  defp build("time", "second", 1), do: half_past()

  defp build("time", "second", 2), do: five_minutes(5..25//5)

  # The hour hand is close to the next hour, which makes it easy to misread.
  defp build("time", "second", 3), do: five_minutes(35..55//5)

  # Money

  defp build("money", _grade, 1) do
    dimes = Enum.random(1..6)
    pennies = Enum.random(2..9)

    cents(
      "You have #{Explain.coin_count(dimes, "dime")} and #{Explain.coin_count(pennies, "penny")}. How much money is that?",
      dimes * 10 + pennies,
      [
        {dimes + pennies, "counted_coins"},
        {dimes * 5 + pennies, "mixed_up_coins"},
        {dimes * 10 + pennies + 10, nil}
      ]
    )
    |> explain(Explain.coins([{dimes, "dime"}, {pennies, "penny"}]))
  end

  defp build("money", _grade, 2) do
    quarters = Enum.random(1..2)
    [dimes, nickels] = Enum.take_random(1..4, 2)
    total = quarters * 25 + dimes * 10 + nickels * 5

    cents(
      "You have #{Explain.coin_count(quarters, "quarter")}, #{Explain.coin_count(dimes, "dime")} and #{Explain.coin_count(nickels, "nickel")}. How much money is that?",
      total,
      [
        {quarters * 25 + dimes * 5 + nickels * 10, "mixed_up_coins"},
        {quarters + dimes + nickels, "counted_coins"},
        {total + 5, nil},
        {total - 10, nil}
      ]
    )
    |> explain(Explain.coins([{quarters, "quarter"}, {dimes, "dime"}, {nickels, "nickel"}]))
  end

  defp build("money", _grade, 3) do
    {cost, left} = pair_with_carry()

    cents(
      "You have #{cost + left}¢. You buy a snack for #{cost}¢. How much money is left?",
      left,
      [
        {left + 10, "forgot_to_borrow"},
        {cost + left + cost, "wrong_operation"},
        {left - 1, "counting_slip"}
      ]
    )
    |> explain(Explain.count_up(cost, cost + left))
  end

  # Other practice skills

  defp build("skip_counting", grade, level) do
    {step, start} =
      case {grade, level} do
        {"second", 1} -> {5, Enum.random(1..12) * 5}
        {"second", 2} -> {100, Enum.random(1..5) * 100}
        {"second", 3} -> {10, Enum.random(11..59)}
        {_, 1} -> {10, Enum.random(1..6) * 10}
        {_, 2} -> {5, Enum.random(1..10) * 5}
        {_, 3} -> {2, Enum.random(1..6) * 2}
      end

    last = start + step * 3

    numbers(
      "What comes next? #{Enum.map_join(0..3, ", ", &(start + step * &1))}, __",
      last + step,
      [{last + 1, "counting_slip"}, {last + step * 2, nil}, {last - step, "wrong_direction"}],
      "Count by #{step}s."
    )
  end

  defp build("equal_groups", _grade, level) do
    size =
      case level do
        1 -> Enum.random([2, 5, 10])
        _ -> Enum.random(3..5)
      end

    groups = Enum.random(3..5)
    thing = Enum.random(@things)

    text =
      if level == 3,
        do:
          "There are #{groups} rows with #{size} chairs in each row. How many chairs are there?",
        else:
          "There are #{groups} bags with #{size} #{thing} in each bag. How many #{thing} are there?"

    numbers(
      text,
      groups * size,
      [
        {groups + size, "wrong_operation"},
        {(groups - 1) * size, nil},
        {(groups + 1) * size, nil}
      ],
      "Add #{size} again and again, #{groups} times."
    )
  end

  defp build("even_odd", _grade, level) do
    highest = Enum.at([4, 9, 49], level - 1)
    word = Enum.random(["even", "odd"])
    {answer_ones, wrong_ones} = if word == "even", do: {0, 1}, else: {1, 0}
    [answer | wrong] = Enum.take_random(1..highest, 4)

    choices(
      "Which number is #{word}?",
      to_string(answer * 2 + answer_ones),
      Enum.map(wrong, &{to_string(&1 * 2 + wrong_ones), nil}),
      "Even numbers can be split into pairs with none left over."
    )
  end

  defp build("shapes", grade, level) do
    bank = if grade == "kindergarten", do: level, else: level + 1
    from_bank(@shapes[bank], "Picture the shape and count carefully.")
  end

  defp build("measurement", _grade, _level),
    do: from_bank(@measurement, "Think about where you have seen each one.")

  # Shared question shapes

  defp count_after(n) do
    numbers(
      "What number comes just after #{n}?",
      n + 1,
      [{n - 1, "wrong_direction"}, {n + 2, "counting_slip"}],
      "Say #{n}, then count one more."
    )
    |> explain(Explain.step(n, n + 1))
  end

  defp small_sum(range) do
    sum = Enum.random(range)
    a = Enum.random(1..(sum - 1))
    add(a, sum - a, near(sum), "Start at #{a} and count on #{sum - a}.")
  end

  defp small_difference(range) do
    a = Enum.random(range)
    b = Enum.random(1..(a - 1))
    subtract(a, b, near(a - b), "Start at #{a} and count back #{b}.")
  end

  defp add(a, b, wrong, hint) do
    numbers("What is #{a} + #{b}?", a + b, wrong ++ [{abs(a - b), "wrong_operation"}], hint)
    |> explain(Explain.sum(a, b))
  end

  defp subtract(a, b, wrong, hint) do
    numbers("What is #{a} - #{b}?", a - b, wrong ++ [{a + b, "wrong_operation"}], hint)
    |> explain(Explain.difference(a, b))
  end

  defp missing_addend(a, sum, wrong) do
    numbers(
      "#{a} + __ = #{sum}",
      sum - a,
      wrong ++ [{a + sum, "wrong_operation"} | near(sum - a)],
      "Count up from #{a} to #{sum}."
    )
    |> explain(Explain.count_up(a, sum))
  end

  defp missing_subtrahend(a, left, wrong) do
    numbers(
      "#{a} - __ = #{left}",
      a - left,
      wrong ++ [{a + left, "wrong_operation"} | near(a - left)],
      "Count up from #{left} to #{a}."
    )
    |> explain(Explain.count_up(left, a))
  end

  defp story(a, b) do
    name = Enum.random(@names)
    thing = Enum.random(@things)
    total = a + b

    case Enum.random([:add, :subtract]) do
      :add ->
        numbers(
          "#{name} has #{a} #{thing} and gets #{b} more. How many #{thing} does #{name} have now?",
          total,
          [{abs(a - b), "wrong_operation"} | slips(a, b, total, "forgot_to_carry", -10)],
          "\"Gets more\" means add."
        )
        |> explain(Explain.sum(a, b))

      :subtract ->
        numbers(
          "#{name} has #{total} #{thing} and gives away #{a}. How many #{thing} does #{name} have left?",
          b,
          [{total + a, "wrong_operation"} | slips(a, b, b, "forgot_to_borrow", 10)],
          "\"Gives away\" means subtract."
        )
        |> explain(Explain.difference(total, a))
    end
  end

  # Regrouping mistakes only make sense for two-digit numbers that regroup.
  defp slips(a, b, answer, mistake, change) do
    if a > 9 and rem(a, 10) + rem(b, 10) > 9,
      do: [{answer + change, mistake} | near(answer)],
      else: near(answer)
  end

  defp extreme(numbers, word) do
    sorted = Enum.sort(numbers)
    {answer, opposite} = if word == "greatest", do: {-1, 0}, else: {0, -1}
    answer = Enum.at(sorted, answer)
    opposite = Enum.at(sorted, opposite)

    wrong =
      for n <- numbers, n != answer, do: {n, if(n == opposite, do: "wrong_direction")}

    list = numbers |> Enum.shuffle() |> Enum.join(", ")

    question =
      numbers(
        "Which number is the #{word}: #{list}?",
        answer,
        wrong,
        "Look at the biggest place first."
      )

    if List.last(sorted) <= 20,
      do: explain(question, Explain.compare(numbers, answer, word)),
      else: question
  end

  defp similar_two_digit do
    [a, b] = 1..9 |> Enum.take_random(2) |> Enum.sort(:desc)

    extreme(
      [a * 10 + b, b * 10 + a, b * 10 + b, a * 10],
      Enum.random(["greatest", "least"])
    )
  end

  defp symbol(range) do
    [a, b] = Enum.take_random(range, 2)
    {answer, opposite} = if a > b, do: {">", "<"}, else: {"<", ">"}

    choices(
      "Which sign makes this true? #{a} __ #{b}",
      answer,
      [{opposite, "wrong_direction"}, {"=", nil}],
      "The open side faces the bigger number."
    )
  end

  defp half_past do
    hour = Enum.random(1..12)

    clock(hour, 30, [
      {time(hour + 1, 30), "wrong_hour"},
      {time(6, hour * 5), "mixed_up_hands"},
      {time(hour, 0), nil},
      {time(hour + 2, 30), nil}
    ])
  end

  defp five_minutes(minutes) do
    hour = Enum.random(1..12)
    minute = Enum.random(minutes)

    clock(hour, minute, [
      {time(hour + 1, minute), "wrong_hour"},
      {time(div(minute, 5), hour * 5), "mixed_up_hands"},
      {time(hour, div(minute, 5)), "mixed_up_hands"},
      {time(hour + 2, minute), nil}
    ])
  end

  defp clock(hour, minute, wrong) do
    "What time does the clock show?"
    |> choices(
      time(hour, minute),
      wrong,
      "The short hand shows the hour. The long hand shows the minutes."
    )
    |> Map.put(:clock, {hour, minute})
    |> explain(Explain.clock(hour, minute))
  end

  defp cents(text, answer, wrong) do
    text
    |> numbers(answer, wrong, "Penny 1¢, nickel 5¢, dime 10¢, quarter 25¢.")
    |> relabel(&"#{&1}¢")
  end

  defp from_bank(bank, hint) do
    {text, answer, wrong} = Enum.random(bank)
    text |> choices(answer, Enum.map(wrong, &{&1, nil}), hint) |> explain(Explain.shape(text))
  end

  # Building a question

  defp numbers(text, answer, wrong, hint) do
    fill = for n <- Enum.shuffle([-3, -2, -1, 1, 2, 3, 4]), do: {answer + n, nil}
    wrong = Enum.reject(wrong ++ fill, fn {n, _} -> n < 0 end)

    choices(
      text,
      to_string(answer),
      Enum.map(wrong, fn {n, mistake} -> {to_string(n), mistake} end),
      hint
    )
  end

  defp choices(text, answer, wrong, hint) do
    wrong =
      wrong
      |> Enum.reject(fn {option, _} -> option == answer end)
      |> Enum.uniq_by(fn {option, _} -> option end)
      |> Enum.take(3)

    %{
      question: text,
      answer: answer,
      options: Enum.shuffle([answer | Enum.map(wrong, &elem(&1, 0))]),
      hint: hint,
      mistakes: for({option, mistake} <- wrong, mistake, into: %{}, do: {option, mistake})
    }
  end

  defp relabel(question, label) do
    %{
      question
      | answer: label.(question.answer),
        options: Enum.map(question.options, label),
        mistakes: Map.new(question.mistakes, fn {option, m} -> {label.(option), m} end)
    }
  end

  # Numbers

  defp near(n), do: [{n + 1, "counting_slip"}, {n - 1, "counting_slip"}]

  # Two one-digit numbers that add up to more than 10
  defp pair_over_ten do
    a = Enum.random(2..9)
    {a, Enum.random((11 - a)..9)}
  end

  # Two-digit numbers that add up to less than 100
  defp pair_with_carry do
    {ones_a, ones_b} = pair_over_ten()
    tens_a = Enum.random(1..7)
    {tens_a * 10 + ones_a, Enum.random(1..(8 - tens_a)) * 10 + ones_b}
  end

  defp pair_without_carry do
    ones_a = Enum.random(1..8)
    tens_a = Enum.random(1..8)

    {tens_a * 10 + ones_a, Enum.random(1..(9 - tens_a)) * 10 + Enum.random(1..(9 - ones_a))}
  end

  defp digits(a, b, c), do: a * 100 + b * 10 + c

  defp time(hour, minute) do
    hour = Integer.mod(hour - 1, 12) + 1
    minute = minute |> rem(60) |> to_string() |> String.pad_leading(2, "0")
    "#{hour}:#{minute}"
  end

  defp count(1, word), do: "1 #{word}"
  defp count(n, word), do: "#{n} #{word}s"

  defp place_name(100), do: "hundred"
  defp place_name(10), do: "ten"
  defp place_name(1), do: "one"
end
