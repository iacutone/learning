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

  # Skills for each grade, covering the topics in Florida's standards. In the math
  # check, the main ones get four questions and the others two. That makes 34, the
  # same as the Star test.
  @main_skills %{
    "kindergarten" => ~w(counting counting_objects comparing addition subtraction),
    "first" => ~w(addition subtraction word_problems place_value),
    "second" => ~w(addition subtraction word_problems place_value)
  }

  @other_skills %{
    "kindergarten" =>
      ~w(positions word_problems missing_numbers place_value measurement shapes data),
    "first" => ~w(counting comparing missing_numbers time money length shapes fractions data),
    "second" => ~w(comparing missing_numbers equal_groups time money length shapes fractions data)
  }

  @names ~w(Mia Sam Leo Ava Noah Zoe Eli Rosa)
  @things ~w(stickers marbles crayons books shells grapes)

  @coins [{"penny", 1}, {"nickel", 5}, {"dime", 10}, {"quarter", 25}]

  @charts [
    ~w(cats dogs fish birds),
    ~w(apples bananas grapes pears),
    ~w(soccer tennis swimming running)
  ]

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
    ]
  }

  @objects [{"⭐", "stars"}, {"🍎", "apples"}, {"🎈", "balloons"}, {"🐟", "fish"}]
  @animals [{"🐶", "Dog"}, {"🐱", "Cat"}, {"🐰", "Rabbit"}, {"🐸", "Frog"}, {"🐷", "Pig"}]
  @positions ~w(First Second Third Fourth Fifth)

  # {question, answer, wrong answers, explanation, picture}
  @measuring [
    {"Which is the heaviest?", "Elephant", ~w(Cat Apple Feather), "An elephant weighs the most.",
     "🐘"},
    {"Which is the lightest?", "Feather", ~w(Chair Dog Book), "A feather weighs the least.", "🪶"},
    {"Which holds the most water?", "Bathtub", ~w(Cup Spoon Bowl),
     "A bathtub is the biggest, so it holds the most.", "🛁"},
    {"Which holds the least water?", "Spoon", ~w(Bathtub Bucket Bowl),
     "A spoon is the smallest, so it holds the least.", "🥄"},
    {"Which is the tallest?", "Tree", ~w(Flower Chair Cat), "A tree is taller than the others.",
     "🌳"}
  ]

  # {shape, the pieces that make it, pieces that don't}
  @made_from [
    {"rectangle", "2 long triangles",
     ["2 small triangles", "2 pointy triangles", "2 wide rectangles"]},
    {"rectangle", "2 squares", ["2 small triangles", "2 pointy triangles", "2 wide rectangles"]},
    {"square", "2 small triangles", ["2 long triangles", "2 pointy triangles", "2 squares"]},
    {"triangle", "2 small triangles", ["2 long triangles", "2 pointy triangles", "2 squares"]}
  ]

  @doc "All skills for a grade."
  def skills(grade), do: Map.fetch!(@main_skills, grade) ++ Map.fetch!(@other_skills, grade)

  @doc "The skill for each question in the math check, in order."
  def check_plan(grade),
    do: skills(grade) ++ skills(grade) ++ @main_skills[grade] ++ @main_skills[grade]

  @doc """
  Returns `count` different questions across a grade's skills, for the game.

  The game can't show pick-all questions or pictures as answers.
  """
  def practice_set(grade, count) do
    skills = grade |> skills() |> Enum.shuffle()

    skills
    |> Stream.cycle()
    |> Enum.take(count)
    |> Enum.reduce([], fn skill, questions ->
      [
        skill
        |> samples(grade, Enum.random(1..3))
        |> Enum.reject(&(&1[:multiple] || &1[:option_pictures]))
        |> unseen(Enum.map(questions, &key/1))
        | questions
      ]
    end)
    |> Enum.shuffle()
  end

  @doc "Generates a question that isn't in `seen`, unless there are none left."
  def new_question(skill, grade, level, seen) do
    skill |> samples(grade, level) |> unseen(seen)
  end

  defp samples(skill, grade, level), do: for(_ <- 1..40, do: generate(skill, grade, level))
  defp unseen(questions, seen), do: Enum.find(questions, hd(questions), &(key(&1) not in seen))

  @doc "Joins the answers to a pick-all question, the same way whatever order they're picked in."
  def join_answers(picks) do
    {last, rest} = picks |> Enum.sort() |> List.pop_at(-1)
    if rest == [], do: last, else: "#{Enum.join(rest, ", ")} and #{last}"
  end

  @doc "The options to pick for a question's answer. There's only one unless it's pick-all."
  def right_answers(%{multiple: true} = question),
    do: String.split(question.answer, [", ", " and "])

  def right_answers(question), do: [question.answer]

  @doc "Every answer a child could give. Pick-all questions need at least two picks."
  def possible_answers(%{multiple: true, options: options}),
    do: for(picks <- subsets(options), length(picks) >= 2, do: join_answers(picks))

  def possible_answers(%{options: options}), do: options

  defp subsets([]), do: [[]]

  defp subsets([first | rest]) do
    rest = subsets(rest)
    rest ++ Enum.map(rest, &[first | &1])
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

  defp build("counting", "first", 1), do: count_after(Enum.random(2..9) * 10 + Enum.random(1..8))

  defp build("counting", "first", 2) do
    {step, start} = Enum.random([{5, Enum.random(2..16) * 5}, {2, Enum.random(1..6) * 2}])
    comes_next(start, step)
  end

  # Crossing a ten or a hundred, up to 120
  defp build("counting", "first", 3) do
    case Enum.random([:after, :before]) do
      :after -> count_after(Enum.random([99, 109, 119, 100, 105, 112]))
      :before -> count_before(Enum.random([100, 110, 120, 90, 80, 70]))
    end
  end

  defp build("counting", _grade, 1) do
    count_after(Enum.random(1..9))
  end

  defp build("counting", _grade, 2) do
    n = Enum.random(5..19)

    case Enum.random([:before, :missing]) do
      :before ->
        count_before(n)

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

  # Crossing into the next ten, such as 29 to 30, or counting by tens
  defp build("counting", _grade, 3) do
    if Enum.random([true, false]),
      do: count_after(Enum.random(2..9) * 10 - 1),
      else: comes_next(Enum.random(1..6) * 10, 10)
  end

  defp build("counting_objects", _grade, level) do
    n = Enum.random(Enum.at([3..7, 8..12, 13..20], level - 1))
    {emoji, name} = Enum.random(@objects)

    numbers(
      "How many #{name} are there?",
      n,
      near(n),
      "Point to each one as you count. Count each one once."
    )
    |> Map.put(:picture, {:objects, emoji, n, false})
    |> explain(Explain.objects(emoji, name, n))
  end

  defp build("positions", _grade, level) do
    animals = Enum.shuffle(@animals)
    place = Enum.random(Enum.at([0..1, 2..4, 0..4], level - 1))
    {_, animal} = Enum.at(animals, place)
    position = Enum.at(@positions, place)

    # Counting from the wrong end of the line
    backwards = 4 - place

    question =
      if level == 3 do
        wrong =
          for {name, index} <- Enum.with_index(@positions),
              index != place,
              do: {name, if(index == backwards, do: "wrong_direction")}

        choices(
          "What place is the #{String.downcase(animal)} in line?",
          position,
          Enum.sort_by(wrong, &is_nil(elem(&1, 1))),
          "Start at the flag and count."
        )
      else
        wrong =
          for {{_, name}, index} <- Enum.with_index(animals),
              index != place,
              do: {name, if(index == backwards, do: "wrong_direction")}

        choices(
          "Which animal is #{String.downcase(position)} in line?",
          animal,
          Enum.sort_by(wrong, &is_nil(elem(&1, 1))),
          "Start at the flag and count."
        )
      end

    line = Enum.map(animals, &elem(&1, 0))

    question
    |> Map.put(:picture, {:line_up, line, nil})
    |> explain(Explain.position(line, place, animal, Enum.take(@positions, place + 1)))
  end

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

  defp build("comparing", "first", 3) do
    case Enum.random([:symbol, :order]) do
      :symbol -> symbol(11..99)
      :order -> in_order()
    end
  end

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

    if Enum.random([true, false]),
      do: ways_to_make(min(sum, 9), 1..9),
      else: missing_addend(Enum.random(1..(sum - 1)), sum, [])
  end

  defp build("addition", "first", 1), do: small_sum(6..10)

  defp build("addition", "first", 2) do
    case Enum.random([:two, :three, :ways]) do
      :two ->
        {a, b} = pair_over_ten()
        add(a, b, near(a + b), "Make 10 first, then add what is left.")

      :three ->
        [a, b, c] = for _ <- 1..3, do: Enum.random(2..6)

        numbers(
          "What is #{a} + #{b} + #{c}?",
          a + b + c,
          [{a + b, "skipped_step"} | near(a + b + c)],
          "Add two of the numbers first, then add the last one."
        )
        |> explain(Explain.three(a, b, c))

      :ways ->
        ways_to_make(Enum.random(11..15), 2..9)
    end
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

  # Three-digit numbers, without carrying
  defp build("addition", "second", 3) do
    {a, b} = three_digit_pair()

    add(
      a,
      b,
      [{a + b + 100, nil}, {a + b - 10, nil}, {a + b + 1, "counting_slip"}],
      "Add the hundreds, then the tens, then the ones."
    )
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
    {a, b} = three_digit_pair()

    subtract(
      a + b,
      a,
      [{b + 100, nil}, {b + 10, nil}, {b + 1, "counting_slip"}],
      "Subtract the hundreds, then the tens, then the ones."
    )
  end

  # Missing numbers and true equations

  defp build("missing_numbers", "kindergarten", level) when level in 1..2 do
    total = if level == 1, do: 5, else: 10
    part = Enum.random(1..(total - 1))

    numbers(
      "#{part} and how many more make #{total}?",
      total - part,
      [{total + part, "wrong_operation"}, {total, nil} | near(total - part)],
      "Start at #{part} and count up to #{total}."
    )
    |> explain(Explain.count_up(part, total))
  end

  defp build("missing_numbers", "kindergarten", 3) do
    a = Enum.random(2..6)
    true_equation(a, Enum.random(2..(10 - a)))
  end

  defp build("missing_numbers", "second", 1), do: build("missing_numbers", "first", 2)

  defp build("missing_numbers", "second", 2) do
    {a, b} = pair_with_carry()

    if Enum.random([true, false]),
      do: missing_addend(a, a + b, [{b + 10, "forgot_to_borrow"}]),
      else: missing_subtrahend(a + b, a, [{b + 10, "forgot_to_borrow"}])
  end

  defp build("missing_numbers", "second", 3) do
    {a, b} = pair_with_carry()

    if Enum.random([true, false]),
      do: balance(a, b, Enum.random(Enum.to_list(11..(a + b - 5)) -- [a, b])),
      else: true_or_false(&pair_with_carry/0)
  end

  defp build("missing_numbers", _grade, 1) do
    total = Enum.random(6..10)
    part = Enum.random(1..(total - 1))

    if Enum.random([true, false]),
      do: missing_addend(part, total, []),
      else: missing_subtrahend(total, part, [])
  end

  defp build("missing_numbers", _grade, 2) do
    {a, b} = pair_over_ten()

    case Enum.random([:add, :first, :subtract, :restate]) do
      :add ->
        missing_addend(a, a + b, [])

      :subtract ->
        missing_subtrahend(a + b, a, [])

      :restate ->
        restate(a + b, a)

      :first ->
        numbers(
          "? + #{a} = #{a + b}",
          b,
          [{a + a + b, "wrong_operation"} | near(b)],
          "Count up from #{a} to #{a + b}."
        )
        |> explain(Explain.count_up(a, a + b))
    end
  end

  defp build("missing_numbers", _grade, 3) do
    {a, b} = pair_over_ten()

    if Enum.random([true, false]),
      do: balance(a, b, Enum.random(Enum.to_list(2..9) -- [a, b])),
      else: true_or_false(&pair_over_ten/0)
  end

  # Place value

  # Teen numbers as ten and some more
  defp build("place_value", "kindergarten", level) do
    ones = Enum.random(1..9)
    n = 10 + ones

    {text, answer, wrong} =
      case level do
        1 -> {"What number is 10 and #{ones} more?", n, [{ones, nil}, {ones * 10, "wrong_place"}]}
        2 -> {"#{n} is 10 and how many more?", ones, [{n, nil}, {1, nil}]}
        3 -> {"#{n} = 10 + ?", ones, [{n + 10, "wrong_operation"}, {n, nil}]}
      end

    text
    |> numbers(answer, wrong ++ near(answer), "Start with 10, then count on.")
    |> explain(
      Explain.blocks(
        "The tall block is 10. Add #{count(ones, "one")}: #{n}. 10 + #{ones} = #{n}.",
        [n]
      )
    )
  end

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
        "#{count(tens, "ten")} and #{count(ones, "one")} make #{tens * 10 + ones}.",
        [tens * 10 + ones]
      )
    )
  end

  defp build("place_value", "first", 3) do
    if Enum.random([true, false]), do: another_way(), else: ten_more_or_less()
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
    case Enum.random([:words, :expanded, :round, :another_way]) do
      :words -> hundreds_tens_ones()
      :expanded -> expanded_form()
      :round -> round_to_ten()
      :another_way -> hundreds_as_tens()
    end
  end

  defp build("place_value", "second", 3) do
    if Enum.random(1..3) == 1, do: hundred_more_or_less(), else: across_a_hundred()
  end

  # Word problems

  defp build("word_problems", "kindergarten", level) when level in 1..2 do
    total = Enum.random(if level == 1, do: 3..5, else: 6..10)
    part = Enum.random(1..(total - 1))
    story(part, total - part)
  end

  defp build("word_problems", "kindergarten", 3) do
    total = Enum.random(5..10)
    part = Enum.random(1..(total - 1))
    name = Enum.random(@names)
    thing = Enum.random(@things)

    numbers(
      "#{name} has #{part} #{thing} and wants #{total}. How many more #{thing} does #{name} need?",
      total - part,
      [{total + part, "wrong_operation"}, {total, nil} | near(total - part)],
      "Start at #{part} and count up to #{total}."
    )
    |> explain(Explain.count_up(part, total))
  end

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
  defp build("time", "second", 3) do
    if Enum.random(1..3) == 1, do: quarter_hour(), else: five_minutes(35..55//5)
  end

  # Money

  defp build("money", "first", 1) do
    {coin, value} = Enum.random(@coins)
    others = for {c, v} <- @coins, c != coin, do: {c, v}
    hint = "A penny is the smallest amount. A quarter is the biggest."

    question =
      if Enum.random([true, false]) do
        choices(
          "How much is this coin worth?",
          "#{value}¢",
          Enum.map(others, fn {_, v} -> {"#{v}¢", "mixed_up_coins"} end),
          hint
        )
        |> Map.put(:picture, {:named_coins, [value]})
      else
        choices(
          "Which coin is worth #{value}¢?",
          String.capitalize(coin),
          Enum.map(others, fn {c, _} -> {String.capitalize(c), "mixed_up_coins"} end),
          hint
        )
      end

    explain(question, Explain.coin(coin, value))
  end

  defp build("money", "first", 2) do
    {coin, value, other} = Enum.random([{"dime", 10, 5}, {"nickel", 5, 10}])
    [coins, pennies] = [Enum.random(1..4), Enum.random(1..4)]

    coin_picture([{coins, coin}, {pennies, "penny"}], coins * value + pennies, [
      {coins + pennies, "counted_coins"},
      {coins * other + pennies, "mixed_up_coins"},
      {coins * value + pennies + value, nil}
    ])
  end

  defp build("money", "first", 3) do
    if Enum.random(1..4) == 1 do
      {coin, answer} = Enum.random([{"dime", 10}, {"nickel", 20}, {"quarter", 4}])

      numbers(
        "How many #{coin}s make one dollar?",
        answer,
        for(n <- [4, 10, 20, 100], n != answer, do: {n, "mixed_up_coins"}),
        "One dollar is 100¢."
      )
      |> explain(Explain.dollar(coin, answer))
    else
      [dimes, nickels, pennies] = [Enum.random(1..4), Enum.random(1..3), Enum.random(1..4)]
      quarters = Enum.random(0..1)
      total = quarters * 25 + dimes * 10 + nickels * 5 + pennies

      coins =
        Enum.reject(
          [{quarters, "quarter"}, {dimes, "dime"}, {nickels, "nickel"}, {pennies, "penny"}],
          &(elem(&1, 0) == 0)
        )

      coin_picture(coins, total, [
        {quarters + dimes + nickels + pennies, "counted_coins"},
        {quarters * 25 + dimes * 5 + nickels * 10 + pennies, "mixed_up_coins"},
        {total - 5, nil},
        {total + 10, nil}
      ])
    end
  end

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

  # Length

  defp build("length", "second", 1), do: ruler(Enum.random(2..9), "How many")

  defp build("length", "second", 2) do
    if Enum.random([true, false]) do
      ruler(Enum.random(3..9) + Enum.random([-0.25, 0.25]), "About how many")
    else
      {a, b} = pair_without_carry()
      longer(a, b)
    end
  end

  defp build("length", "second", 3) do
    [short, long] = 2..9 |> Enum.take_random(2) |> Enum.sort()
    unit = Enum.random(~w(inches feet centimeters))

    numbers(
      "What is the perimeter of this rectangle, in #{unit}?",
      2 * (short + long),
      [
        {short + long, "half_perimeter"},
        {2 * long + short, "half_perimeter"},
        {short * long, nil}
      ],
      "The perimeter is the distance all the way around. Add all 4 sides."
    )
    |> Map.put(:picture, {:perimeter, long, short})
    |> explain(Explain.perimeter(long, short))
  end

  defp build("length", _grade, 1), do: compare_pencils()

  defp build("length", _grade, 2), do: ruler(Enum.random(2..9), "How many")

  defp build("length", _grade, 3) do
    if Enum.random([true, false]) do
      ruler(Enum.random(3..9) + Enum.random([-0.25, 0.25]), "About how many")
    else
      {a, b} = pair_over_ten()
      longer(a, b)
    end
  end

  defp build("measurement", _grade, 1), do: compare_pencils()

  defp build("measurement", _grade, 2) do
    {text, answer, wrong, explanation, emoji} = Enum.random(@measuring)

    text
    |> choices(answer, Enum.map(wrong, &{&1, nil}), "Picture each one next to the others.")
    |> explain(%{text: explanation, picture: {:emoji, emoji}})
  end

  defp build("measurement", _grade, 3) do
    n = Enum.random(3..9)

    numbers(
      "How many cubes long is the pencil?",
      n,
      near(n),
      "Count the cubes under the pencil."
    )
    |> Map.put(:picture, {:cubes, n, false})
    |> explain(Explain.cubes(n))
  end

  # Fractions

  defp build("fractions", grade, 1) do
    shape = Enum.random(~w(circle rectangle))
    {parts, name, _} = Enum.random(fractions(grade))

    question =
      if Enum.random([true, false]),
        do:
          fraction(
            "This #{shape} is cut into #{parts} equal parts. What is each part called?",
            name
          ),
        else:
          numbers(
            "How many equal parts does this #{shape} have?",
            parts,
            [{parts - 1, "counting_slip"}, {parts + 1, "counting_slip"}],
            "Count each part once."
          )

    question
    |> Map.put(:picture, {:parts, shape, parts, 0})
    |> explain(Explain.parts(shape, parts))
  end

  defp build("fractions", grade, 2) do
    if Enum.random([true, false]), do: which_shows(grade), else: name_or_count(grade)
  end

  defp build("fractions", grade, 3) do
    name = Enum.random(@names)
    {food, shape} = Enum.random([{"pizza", "circle"}, {"sandwich", "rectangle"}])

    case Enum.random([:cut, :share, :biggest, :half]) do
      :cut ->
        {parts, _, word} = Enum.random(fractions(grade))

        numbers(
          "#{name} cuts a #{food} into #{word}. How many pieces are there?",
          parts,
          other_parts(parts) ++ [{parts + 1, nil}, {1, nil}],
          "Halves are 2 equal parts, thirds are 3, and fourths are 4."
        )
        |> explain(Explain.parts(shape, parts))

      :share ->
        {parts, answer, _} = Enum.random(fractions(grade))
        friends = Enum.at(~w(Two Three Four), parts - 2)

        "#{friends} friends share one #{food} equally. How much does each friend get?"
        |> fraction(answer)
        |> explain(Explain.parts(shape, parts))

      :biggest ->
        choices(
          "Which is the biggest piece of the same #{food}?",
          "One half",
          [{"One fourth", "wrong_direction"}, {"One sixth", nil}, {"One eighth", nil}],
          "Fewer pieces means each piece is bigger."
        )
        |> explain(Explain.biggest_part(shape))

      :half ->
        numbers(
          "#{name} cuts a #{food} into 4 equal pieces and eats half of it. How many pieces does #{name} eat?",
          2,
          [{4, nil}, {1, "mixed_up_parts"}, {3, nil}],
          "Split the 4 pieces into 2 equal groups."
        )
        |> explain(Explain.half_of_four(shape))
    end
  end

  # Tally charts and picture graphs

  defp build("data", grade, 1) do
    {rows, picture} = chart(grade, most_votes(grade))
    [{name, answer}, {_, other} | _] = Enum.shuffle(rows)

    numbers(
      "How many children picked #{name}?",
      answer,
      [{other, "wrong_row"} | near(answer)],
      "Find #{name}, then count along that row."
    )
    |> Map.put(:picture, picture)
    |> explain(Explain.chart("Look along the #{name} row and count: #{answer}.", picture))
  end

  defp build("data", grade, 2) do
    {rows, picture} = chart(grade, most_votes(grade))
    sorted = Enum.sort_by(rows, &elem(&1, 1))
    [{fewest, low} | _] = sorted
    {most, high} = List.last(sorted)

    {word, answer, opposite, number} =
      Enum.random([{"most", most, fewest, high}, {"fewest", fewest, most, low}])

    choices(
      "Which did the #{word} children pick?",
      String.capitalize(answer),
      for(
        {name, _} <- rows,
        name != answer,
        do: {String.capitalize(name), if(name == opposite, do: "wrong_direction")}
      ),
      "Compare the rows. Which has the #{word}?"
    )
    |> Map.put(:picture, picture)
    |> explain(
      Explain.chart(
        "#{count_children(number)} picked #{answer}. That's the #{word}.",
        picture
      )
    )
  end

  defp build("data", grade, 3) do
    # Kindergarten totals stay within 10, and first grade totals within 20.
    highest = %{"kindergarten" => 4, "first" => 6, "second" => 10}[grade]
    {rows, picture} = chart(grade, highest, 3)
    [{less, b}, _, {more, a}] = Enum.sort_by(rows, &elem(&1, 1))
    counts = Enum.map(rows, &elem(&1, 1))
    total = Enum.sum(counts)

    if Enum.random([true, false]) do
      numbers(
        "How many more children picked #{more} than #{less}?",
        a - b,
        [{a + b, "wrong_operation"}, {a, "wrong_row"} | near(a - b)],
        "Count both rows, then subtract."
      )
      |> explain(
        Explain.chart(
          "#{a} picked #{more} and #{b} picked #{less}. #{a} - #{b} = #{a - b}.",
          picture
        )
      )
    else
      numbers(
        "How many children answered in all?",
        total,
        [{a, "wrong_row"} | near(total)],
        "Count every row, then add."
      )
      |> explain(Explain.chart("Add the rows: #{Enum.join(counts, " + ")} = #{total}.", picture))
    end
    |> Map.put(:picture, picture)
  end

  # Equal groups, and even and odd numbers

  defp build("equal_groups", _grade, level) do
    if level < 3 and Enum.random([true, false]), do: even_or_odd(level), else: groups(level)
  end

  # Shapes

  defp build("shapes", "kindergarten", level) do
    cond do
      level == 1 and Enum.random([true, false]) -> shape_question(Explain.kindergarten_shapes())
      level == 3 and Enum.random([true, false]) -> made_from()
      true -> from_bank(@shapes[level], "Picture the shape and count carefully.")
    end
  end

  defp build("shapes", "first", level) do
    if level == 3 and Enum.random([true, false]),
      do: made_from(),
      else: shape_question(Explain.first_grade_shapes(level))
  end

  defp build("shapes", "second", level), do: shape_question(Explain.second_grade_shapes(level))

  # Shared question shapes

  defp shape_question(bank) do
    {text, answer, wrong, picture, explanation} = Enum.random(bank)

    question =
      text
      |> choices(
        answer,
        Enum.map(wrong, &{&1, nil}),
        "Look at the sides and corners, or picture the shape."
      )
      |> explain(explanation)

    if picture, do: Map.put(question, :picture, picture), else: question
  end

  # Up to 5 groups of 5, as in Florida's standards
  defp groups(level) do
    [groups, size] = for _ <- 1..2, do: Enum.random(if level == 1, do: 2..3, else: 3..5)
    {emoji, name} = Enum.random(@objects)

    question =
      numbers(
        if(level == 3,
          do:
            "There are #{groups} rows with #{size} #{name} in each row. How many #{name} are there?",
          else:
            "There are #{groups} bags with #{size} #{name} in each bag. How many #{name} are there?"
        ),
        groups * size,
        [
          {groups + size, "wrong_operation"},
          {(groups - 1) * size, nil},
          {(groups + 1) * size, nil}
        ],
        "Add #{size} again and again, #{groups} times."
      )

    explain(question, Explain.groups(emoji, groups, size))
  end

  defp even_or_odd(level) do
    highest = Enum.at([5, 9], level - 1)
    word = Enum.random(["even", "odd"])
    {answer_ones, wrong_ones} = if word == "even", do: {0, 1}, else: {1, 0}
    [answer | wrong] = Enum.take_random(1..highest, 4)
    answer = answer * 2 + answer_ones

    choices(
      "Which number is #{word}?",
      to_string(answer),
      Enum.map(wrong, &{to_string(&1 * 2 + wrong_ones), nil}),
      "Even numbers can be split into pairs with none left over."
    )
    |> explain(Explain.pairs(answer))
  end

  defp comes_next(start, step) do
    last = start + step * 3

    numbers(
      "What comes next? #{Enum.map_join(0..3, ", ", &(start + step * &1))}, __",
      last + step,
      [{last + 1, "counting_slip"}, {last + step * 2, nil}, {last - step, "wrong_direction"}],
      "Count by #{step}s."
    )
    |> explain(Explain.skip_count(last - step, step))
  end

  defp balance(a, b, c) do
    total = a + b

    numbers(
      "#{a} + #{b} = #{c} + ?",
      total - c,
      [{total, "skipped_step"}, {total + c, "wrong_operation"} | near(total - c)],
      "Both sides must make the same number."
    )
    |> explain(Explain.balance(a, b, c))
  end

  defp true_equation(a, b) do
    total = a + b

    choices(
      "Which one is true?",
      "#{a} + #{b} = #{total}",
      [
        {"#{a} + #{b} = #{total + 1}", "counting_slip"},
        {"#{total} - #{a} = #{b + 1}", "counting_slip"},
        {"#{total} = #{a} + #{b - 1}", "counting_slip"}
      ],
      "Work out both sides. They must be the same."
    )
    |> explain(Explain.true_sum(a, b))
  end

  # "All" could be two or three, so children have to check every answer.
  defp ways_to_make(total, range) do
    pairs = fn sum -> for a <- range, b <- range, a >= b, a + b == sum, do: {a, b} end
    ways = pairs.(total)
    right = Enum.take_random(ways, Enum.random(2..min(3, length(ways))))
    wrong = Enum.take_random(pairs.(total + 1) ++ pairs.(total - 1), 4 - length(right))
    names = &Enum.map(&1, fn {a, b} -> "#{a} + #{b}" end)

    "Pick all the ways to make #{total}."
    |> pick_all(
      names.(right),
      names.(wrong),
      "Add each pair. There's more than one right answer."
    )
    |> explain(Explain.ways(right, join_answers(names.(right))))
  end

  defp restate(total, a) do
    right = ["#{a} + ? = #{total}", "? + #{a} = #{total}"]

    "Pick all the addition facts that match #{total} - #{a} = ?"
    |> pick_all(
      right,
      ["#{total} + #{a} = ?", "#{total} + ? = #{a}"],
      "You start with #{total}, so #{total} is the total."
    )
    |> explain(Explain.restate(total, a, join_answers(right)))
  end

  defp true_or_false(pair) do
    {a, b} = pair.()
    if Enum.random([true, false]), do: true_equation(a, b), else: false_equation(pair)
  end

  # The false one is written like one of the true ones, so its shape gives nothing away.
  defp false_equation(pair) do
    [{a, b}, {c, d}, {e, f}, {g, h}] = for _ <- 1..4, do: pair.()
    claimed = a + b + Enum.random([1, -1])
    answer = Enum.random(["#{a} + #{b} = #{claimed}", "#{claimed} = #{a} + #{b}"])

    choices(
      "Which equation is false?",
      answer,
      [
        {"#{c} + #{d} = #{c + d}", nil},
        {"#{e} + #{f} = #{e + 1} + #{f - 1}", nil},
        {"#{g + h} = #{g} + #{h}", nil}
      ],
      "Work out both sides. Look for the one where they don't match."
    )
    |> explain(Explain.false_sum(a, b, answer))
  end

  # Trades a ten for ten ones, such as 34 as 2 tens and 14 ones
  defp another_way do
    [tens, ones] = Enum.take_random(1..9, 2)
    tens = max(tens, 2)
    ones = if ones == tens, do: 1, else: ones
    way = fn tens, ones -> "#{count(tens, "ten")} and #{count(ones, "one")}" end
    answer = way.(tens - 1, ones + 10)

    choices(
      "One way to show #{tens * 10 + ones} is #{way.(tens, ones)}. Which is another way?",
      answer,
      [
        {way.(ones, tens), "wrong_place"},
        {way.(tens * 10, ones), "wrong_place"},
        {way.(tens, 0), nil}
      ],
      "Trade 1 ten for 10 ones."
    )
    |> explain(Explain.trade(tens, ones, answer))
  end

  defp hundreds_as_tens do
    [a, b, c] = Enum.take_random(1..9, 3)
    ones = count(c, "one")
    answer = "#{a * 10 + b} tens and #{ones}"

    choices(
      "One way to show #{digits(a, b, c)} is #{count(a, "hundred")}, #{count(b, "ten")} and #{ones}. " <>
        "Which is another way?",
      answer,
      [
        {"#{count(a, "ten")} and #{b * 10 + c} ones", "wrong_place"},
        {"#{a * 10 + b} hundreds and #{ones}", "wrong_place"},
        {"#{b * 10 + a} tens and #{ones}", "wrong_place"}
      ],
      "1 hundred is the same as 10 tens."
    )
    |> explain(
      Explain.blocks(
        "Each hundred is 10 tens, so #{count(a, "hundred")} and #{count(b, "ten")} make " <>
          "#{a * 10 + b} tens. That's #{answer}.",
        [digits(a, b, c)]
      )
    )
  end

  defp name_or_count(grade) do
    shape = Enum.random(~w(circle rectangle))
    {parts, name, word} = Enum.random(fractions(grade))

    question =
      if Enum.random([true, false]),
        do:
          "How much of this #{shape} is shaded?"
          |> fraction(name)
          |> Map.put(:picture, {:parts, shape, parts, 1}),
        else:
          numbers(
            "How many #{word} make one whole #{shape}?",
            parts,
            other_parts(parts) ++ [{1, nil}, {parts + 1, nil}],
            "Halves are 2 equal parts, thirds are 3, and fourths are 4."
          )

    explain(question, Explain.parts(shape, parts))
  end

  # Only one picture has the right number of equal parts.
  defp which_shows(grade) do
    shape = Enum.random(~w(circle rectangle))
    {parts, _, word} = Enum.random(fractions(grade))
    equal = &{"#{&1} equal parts", {:parts, shape, &1, 0}}
    others = [2, 3, 4, 6] |> List.delete(parts) |> Enum.shuffle() |> Enum.map(equal)

    uneven =
      [{"#{parts} strips that aren't equal", {:uneven_strips, shape, parts}}] ++
        if shape == "circle",
          do: [{"#{parts} slices that aren't equal", {:uneven_slices, parts}}],
          else: []

    wrong = Enum.take(uneven ++ others, 3)
    {answer, picture} = equal.(parts)

    "Which #{shape} shows #{word}?"
    |> choices(
      answer,
      Enum.map(wrong, fn {name, _} ->
        {name, if(name =~ "equal parts", do: "mixed_up_parts", else: "uneven_parts")}
      end),
      "Look for #{parts} parts that are all the same size."
    )
    |> Map.put(:option_pictures, Map.new([{answer, picture} | wrong]))
    |> explain(Explain.parts(shape, parts))
  end

  defp made_from do
    {shape, pieces, wrong} = Enum.random(@made_from)

    "This #{shape} is made from two smaller shapes. Which two?"
    |> choices(pieces, Enum.map(wrong, &{&1, nil}), "Picture sliding the two shapes together.")
    |> Map.put(:picture, {:made, shape, nil})
    |> Map.put(:option_pictures, Map.new([pieces | wrong], &{&1, {:pieces, &1}}))
    |> explain(Explain.made_from(shape, pieces))
  end

  defp ten_more_or_less do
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

  defp hundreds_tens_ones do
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
        "#{count(a, "hundred")}, #{count(b, "ten")} and #{count(c, "one")} make #{digits(a, b, c)}.",
        [digits(a, b, c)]
      )
    )
  end

  defp expanded_form do
    [a, b, c] = Enum.take_random(1..9, 3)

    numbers(
      "Which number is #{a * 100} + #{b * 10} + #{c}?",
      digits(a, b, c),
      [
        {digits(a, c, b), "wrong_place"},
        {digits(b, a, c), "wrong_place"},
        {digits(c, b, a), "wrong_place"}
      ],
      "Put the hundreds first, then the tens, then the ones."
    )
    |> explain(
      Explain.blocks(
        "#{count(a, "hundred")}, #{count(b, "ten")} and #{count(c, "one")} make #{digits(a, b, c)}.",
        [digits(a, b, c)]
      )
    )
  end

  defp round_to_ten do
    lower = Enum.random(1..9) * 10
    n = lower + Enum.random(1..9)
    {answer, other} = if n - lower >= 5, do: {lower + 10, lower}, else: {lower, lower + 10}

    numbers(
      "Round #{n} to the nearest ten.",
      answer,
      [{other, "wrong_direction"}, {n + 10, nil}, {n + 1, nil}],
      "Which ten is #{n} closest to? If it's in the middle, go up."
    )
    |> explain(Explain.round(n, answer, other))
  end

  defp hundred_more_or_less do
    n = digits(Enum.random(2..8), Enum.random(1..9), Enum.random(0..9))
    {word, step} = Enum.random([{"more", 100}, {"less", -100}])

    numbers(
      "What is 100 #{word} than #{n}?",
      n + step,
      [
        {n + div(step, 10), "wrong_place"},
        {n - step, "wrong_direction"},
        {n + div(step, 100), "wrong_place"}
      ],
      "Only the hundreds digit changes."
    )
    |> explain(Explain.hundred_step(n, n + step))
  end

  # Crossing a hundred, such as 10 more than 295
  defp across_a_hundred do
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

  defp compare_pencils do
    lengths = Enum.take_random([3, 4.5, 6, 7.5, 9], 3)
    rows = Enum.zip(~w(A B C), lengths)
    {word, pick} = Enum.random([{"longest", &Enum.max_by/2}, {"shortest", &Enum.min_by/2}])
    {answer, _} = pick.(rows, &elem(&1, 1))
    opposite = if word == "longest", do: &Enum.min_by/2, else: &Enum.max_by/2
    {opposite, _} = opposite.(rows, &elem(&1, 1))

    choices(
      "Which pencil is the #{word}?",
      answer,
      for(
        {name, _} <- rows,
        name != answer,
        do: {name, if(name == opposite, do: "wrong_direction")}
      ),
      "The pencils start at the same place. Look at where they end."
    )
    |> Map.update!(:options, &Enum.sort/1)
    |> Map.put(:picture, {:pencils, rows, nil})
    |> explain(Explain.pencils(rows, answer, word))
  end

  defp longer(a, b) do
    unit = Enum.random(~w(inches centimeters))

    numbers(
      "A ribbon is #{a + b} #{unit} long. A string is #{a} #{unit} long. How many #{unit} longer is the ribbon?",
      b,
      [{a + b + a, "wrong_operation"}, {a + b, nil}, {b + 1, "counting_slip"}],
      "\"How much longer\" asks for the difference. Subtract."
    )
    |> explain(Explain.count_up(a, a + b))
  end

  defp quarter_hour do
    hour = Enum.random(1..12)

    {words, minute, answer_hour, other} =
      Enum.random([
        {"quarter past", 15, hour, time(hour, 45)},
        {"quarter till", 45, hour - 1, time(hour, 15)}
      ])

    choices(
      "Which clock time means #{words} #{hour}?",
      time(answer_hour, minute),
      [
        {other, "wrong_direction"},
        {time(answer_hour, 25), nil},
        {time(answer_hour + 1, 30), nil}
      ],
      "A quarter of an hour is 15 minutes."
    )
    |> explain(Explain.quarter_hour(Integer.mod(answer_hour - 1, 12) + 1, minute, words, hour))
  end

  # {parts, name of one part, name of the parts}
  defp fractions("first"), do: [{2, "One half", "halves"}, {4, "One fourth", "fourths"}]
  defp fractions("second"), do: [{3, "One third", "thirds"} | fractions("first")]

  defp other_parts(parts), do: for(n <- [2, 4], n != parts, do: {n, "mixed_up_parts"})

  defp count_before(n) do
    numbers(
      "What number comes just before #{n}?",
      n - 1,
      [{n + 1, "wrong_direction"}, {n - 2, "counting_slip"}],
      "Count up to #{n}. What did you say just before it?"
    )
    |> explain(Explain.step(n, n - 1))
  end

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
      "#{a} + ? = #{sum}",
      sum - a,
      wrong ++ [{a + sum, "wrong_operation"} | near(sum - a)],
      "Count up from #{a} to #{sum}."
    )
    |> explain(Explain.count_up(a, sum))
  end

  defp missing_subtrahend(a, left, wrong) do
    numbers(
      "#{a} - ? = #{left}",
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
      else: explain(question, Explain.order(sorted, answer, word))
  end

  defp similar_two_digit do
    [a, b] = 1..9 |> Enum.take_random(2) |> Enum.sort(:desc)

    extreme(
      [a * 10 + b, b * 10 + a, b * 10 + b, a * 10],
      Enum.random(["greatest", "least"])
    )
  end

  defp in_order do
    [a, b, c] = 11..99 |> Enum.take_random(3) |> Enum.sort()

    choices(
      "Which list goes from least to greatest?",
      "#{a}, #{b}, #{c}",
      [
        {"#{c}, #{b}, #{a}", "wrong_direction"},
        {"#{b}, #{a}, #{c}", nil},
        {"#{a}, #{c}, #{b}", nil}
      ],
      "Look at the tens first. Start with the smallest number."
    )
    |> explain(Explain.order([a, b, c]))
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
    |> explain(Explain.symbol(a, b, answer))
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

  defp coin_picture(coins, total, wrong) do
    "How much money is this?"
    |> cents(total, wrong)
    |> Map.put(:picture, {:named_coins, Explain.coin_values(coins)})
    |> explain(Explain.coins(coins))
  end

  # `length` can fall between two marks, when the question asks "about how many"
  defp ruler(length, words) do
    unit = Enum.random(~w(inches centimeters))
    answer = round(length)

    numbers(
      "#{words} #{unit} long is the pencil?",
      answer,
      near(answer),
      "Look at where the pencil ends. Which number is it closest to?"
    )
    |> Map.put(:picture, {:ruler, length, unit, nil})
    |> explain(Explain.ruler(length, unit))
  end

  defp fraction(text, answer) do
    wrong =
      for name <- ["One half", "One fourth", "One third"],
          name != answer,
          do: {name, "mixed_up_parts"}

    choices(
      text,
      answer,
      wrong ++ [{"One whole", nil}],
      "2 equal parts are halves, 3 are thirds, and 4 are fourths."
    )
  end

  defp most_votes("kindergarten"), do: 6
  defp most_votes("first"), do: 9
  defp most_votes("second"), do: 10

  # A chart with a different number in each row
  defp chart(grade, highest, size \\ 4) do
    names = Enum.random(@charts)
    counts = Enum.take_random(1..highest, size)
    rows = names |> Enum.take(size) |> Enum.zip(counts)

    kinds =
      %{
        "kindergarten" => [:pictograph],
        "first" => [:tally, :pictograph],
        "second" => [:tally, :pictograph, :bar_graph]
      }[grade]

    case Enum.random(kinds) do
      :pictograph -> {rows, {:pictograph, "🙂", rows}}
      kind -> {rows, {kind, rows}}
    end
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

  defp pick_all(text, right, wrong, hint) do
    %{
      question: text,
      multiple: true,
      answer: join_answers(right),
      options: Enum.shuffle(right ++ wrong),
      hint: hint,
      mistakes: %{}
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

  defp three_digit_pair do
    {a, b} = pair_without_carry()
    hundreds = Enum.random(1..8)
    {hundreds * 100 + a, Enum.random(1..(9 - hundreds)) * 100 + b}
  end

  defp digits(a, b, c), do: a * 100 + b * 10 + c

  defp time(hour, minute) do
    hour = Integer.mod(hour - 1, 12) + 1
    minute = minute |> rem(60) |> to_string() |> String.pad_leading(2, "0")
    "#{hour}:#{minute}"
  end

  defp count(1, word), do: "1 #{word}"
  defp count(n, word), do: "#{n} #{word}s"

  defp count_children(1), do: "1 child"
  defp count_children(n), do: "#{n} children"

  defp place_name(100), do: "hundred"
  defp place_name(10), do: "ten"
  defp place_name(1), do: "one"
end
