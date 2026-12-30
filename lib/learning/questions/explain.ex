defmodule Learning.Questions.Explain do
  @moduledoc """
  Short explanations shown after a miss, each with a picture to draw.
  Some questions show one of these pictures too.

  Pictures are data, drawn by `LearningWeb.PictureComponents`:

    * `{:line, min, max, from, to}` - a number line with one jump
    * `{:marks, min, max, numbers, answer}` - a number line with dots
    * `{:jumps, points}` - an open number line, not to scale
    * `{:blocks, numbers}` - hundreds, tens and ones blocks
    * `{:order, numbers, answer}` - numbers in order, not to scale
    * `{:named_coins, values}` - coins with names, not values
    * `{:pencils, rows, answer}`, `{:ruler, length, unit, answer}`
    * `{:parts, shape, parts, shaded}` - a circle or rectangle in equal parts
    * `{:tally, rows}`, `{:pictograph, emoji, rows}`, `{:bar_graph, rows}`
    * `{:objects, emoji, count, numbered}`, `{:line_up, emojis, marked_index}`
    * `{:cubes, count, numbered}`, `{:perimeter, long, short}`
    * `{:groups, emoji, groups, size}`, `{:pairs, count}`, `{:symmetry, shape}`
    * `{:uneven_strips, shape, parts}`, `{:uneven_slices, parts}` - parts that aren't equal
    * `{:pieces, name}`, `{:made, shape, pieces}` - two shapes, and what they make
    * `{:traded, tens, ones}` - tens and ones blocks, with more than 9 ones
    * `{:plain_shape, name}` - a shape without its corners marked
    * `{:coins, values}`, `{:clock, hour, minute}`, `{:shape, name}`, `{:emoji, text}`
  """

  @coins %{"quarter" => 25, "dime" => 10, "nickel" => 5, "penny" => 1}

  # Keyed by question, for the shapes in the kindergarten check
  @shapes %{
    "Which shape is round with no corners?" =>
      {"A circle is round all the way, with no corners.", {:shape, "circle"}},
    "Which shape has 3 sides?" => {"Count the sides: 1, 2, 3. A triangle.", {:shape, "triangle"}},
    "Which shape has 4 sides that are all the same length?" =>
      {"A square has 4 sides, and they are all the same length.", {:shape, "square"}},
    "Which shape does a slice of pizza look like?" =>
      {"A slice of pizza has 3 sides, like a triangle.", {:shape, "triangle"}},
    "Which shape does a door look like?" =>
      {"A door has 2 long sides and 2 short sides, like a rectangle.", {:shape, "rectangle"}},
    "How many sides does a triangle have?" => {"Count the sides: 1, 2, 3.", {:shape, "triangle"}},
    "How many corners does a square have?" =>
      {"Count the dots on the corners: 1, 2, 3, 4.", {:shape, "square"}},
    "How many sides does a rectangle have?" =>
      {"Count the sides: 1, 2, 3, 4.", {:shape, "rectangle"}},
    "How many corners does a circle have?" =>
      {"A circle is round all the way, so it has 0 corners.", {:shape, "circle"}},
    "How many corners does a triangle have?" =>
      {"Count the dots on the corners: 1, 2, 3.", {:shape, "triangle"}},
    "Which solid shape does a ball look like?" =>
      {"A ball is round every way you turn it. That's a sphere.", {:emoji, "⚽"}},
    "Which solid shape does a number cube look like?" =>
      {"A number cube has square sides. That's a cube.", {:emoji, "🎲"}},
    "Which solid shape does a party hat look like?" =>
      {"A party hat has a round bottom and a point on top. That's a cone, like an ice cream cone.",
       {:emoji, "🍦"}},
    "Which solid shape does a can of soup look like?" =>
      {"A can has a circle at each end. That's a cylinder.", {:emoji, "🥫"}},
    "Which of these is a flat shape?" =>
      {"You can draw a circle flat on paper. You can pick up the others.", {:shape, "circle"}}
  }

  def shape(question) do
    case @shapes[question] do
      nil -> nil
      {text, picture} -> new(text, picture)
    end
  end

  @doc "One step along the number line."
  def step(from, to) do
    text =
      if to > from,
        do: "Say #{from}, then count one more: #{to}.",
        else: "Go back one from #{from}: #{to}."

    new(text, {:line, max(from - 3, 0), from + 3, from, to})
  end

  @doc "Which of several numbers up to 20 is the greatest or least."
  def compare(numbers, answer, word) do
    side = if word == "greatest", do: "right", else: "left"

    new(
      "Numbers get bigger as you go right. #{answer} is the furthest #{side}.",
      {:marks, 0, if(Enum.max(numbers) > 10, do: 20, else: 10), numbers, answer}
    )
  end

  def between(n),
    do:
      new(
        "#{n} is right between #{n - 1} and #{n + 1}.",
        {:marks, n - 3, n + 3, [n - 1, n, n + 1], n}
      )

  def sum(a, b) when a + b <= 20,
    do: new("Start at #{a}. Jump ahead #{b}. You land on #{a + b}.", line(a, a + b))

  # Hundreds, then tens, then ones
  def sum(a, b) when a >= 100 do
    points = Enum.scan([a | place_values(b)], &(&2 + &1))
    new("Add #{list(place_values(b))} to #{a}: #{list(tl(points))}.", {:jumps, points})
  end

  def sum(a, b) do
    ones = rem(a, 10) + rem(b, 10)

    text =
      if ones > 9,
        do:
          "#{rem(a, 10)} ones and #{rem(b, 10)} ones make #{ones} ones. Trade 10 ones for 1 ten. " <>
            "Now there are #{tens_and_ones(a + b)}: #{a + b}.",
        else: "Put them together: #{tens_and_ones(a + b)}. That's #{a + b}."

    new(text, {:blocks, [a, b]})
  end

  def difference(a, b) when a <= 20,
    do: new("Start at #{a}. Jump back #{b}. You land on #{a - b}.", line(a, a - b))

  # Back to the ten, then the rest
  def difference(a, b) when b < 10 and rem(a, 10) in 1..(b - 1)//1 do
    ones = rem(a, 10)
    ten = a - ones

    new(
      "Jump back #{ones} to #{ten}. You still need to go back #{b - ones} more. You land on #{a - b}.",
      {:jumps, [a, ten, a - b]}
    )
  end

  def difference(a, b) when b < 10,
    do: new("Start at #{a}. Jump back #{b}. You land on #{a - b}.", {:jumps, [a, a - b]})

  def difference(a, b) when a >= 100 do
    points = Enum.scan([a | place_values(b)], &(&2 - &1))
    new("Take #{list(place_values(b))} away from #{a}: #{list(tl(points))}.", {:jumps, points})
  end

  def difference(a, b), do: count_up(b, a)

  @doc "Finds a difference by counting up from the smaller number."
  def count_up(from, to) when to <= 20,
    do: new("Count up from #{from} to #{to}. That's #{to - from}.", line(from, to))

  def count_up(from, to) do
    next_ten = div(from + 9, 10) * 10
    last_ten = div(to, 10) * 10
    points = if next_ten <= last_ten, do: [from, next_ten, last_ten, to], else: [from, to]
    points = Enum.dedup(points)
    jumps = points |> Enum.zip(tl(points)) |> Enum.map(fn {a, b} -> b - a end)

    total =
      if length(jumps) > 1,
        do: "Add the jumps: #{Enum.join(jumps, " + ")} = #{to - from}.",
        else: "That's #{to - from}."

    new("Count up from #{from} to #{to}. #{total}", {:jumps, points})
  end

  def two_steps(a, b, c) do
    new(
      "First, #{a} + #{b} = #{a + b}. Then, #{a + b} - #{c} = #{a + b - c}.",
      {:jumps, [a, a + b, a + b - c]}
    )
  end

  def blocks(text, numbers), do: new(text, {:blocks, numbers})

  @doc "Two- or three-digit numbers in order, with the greatest or least marked."
  def order(sorted, answer, word) do
    new(
      "#{compare_places(answer)} #{answer} is the #{word}.",
      {:order, sorted, answer}
    )
  end

  def order(sorted) do
    new(
      "Compare the tens first. If they match, compare the ones. In order: #{Enum.join(sorted, ", ")}.",
      {:order, sorted, nil}
    )
  end

  def symbol(a, b, sign) do
    word = if sign == ">", do: "more", else: "less"
    text = "#{a} is #{word} than #{b}. The open side faces the bigger number: #{a} #{sign} #{b}."
    picture = if a >= 100, do: {:order, Enum.sort([a, b]), nil}, else: {:blocks, [a, b]}
    new(text, picture)
  end

  defp compare_places(n) when n >= 100,
    do: "Compare the hundreds first. If they match, compare the tens, then the ones."

  defp compare_places(_n), do: "Compare the tens first. If they match, compare the ones."

  def skip_count(from, step) do
    points = [from, from + step, from + step * 2]
    new("Count by #{step}s: #{Enum.join(points, ", ")}.", {:jumps, points})
  end

  def three(a, b, c) do
    new(
      "First, #{a} + #{b} = #{a + b}. Then, #{a + b} + #{c} = #{a + b + c}.",
      {:jumps, [a, a + b, a + b + c]}
    )
  end

  def balance(a, b, c) do
    total = a + b
    %{picture: picture} = count_up(c, total)

    new(
      "#{a} + #{b} = #{total}. Count up from #{c} to #{total}. That's #{total - c}.",
      picture
    )
  end

  def true_sum(a, b) do
    %{text: text, picture: picture} = sum(a, b)
    new("#{text} So #{a} + #{b} = #{a + b}.", picture)
  end

  def false_sum(a, b, equation) do
    %{picture: picture} = sum(a, b)
    new("#{a} + #{b} is #{a + b}, so #{equation} is false.", picture)
  end

  def ways([{a, b} | _] = pairs, answer) do
    %{picture: picture} = sum(a, b)
    new("#{answer} #{if length(pairs) == 2, do: "both", else: "all"} make #{a + b}.", picture)
  end

  def restate(total, a, answer) do
    %{picture: picture} = count_up(a, total)
    new("#{total} is the total, so it goes after the equals sign: #{answer}.", picture)
  end

  def trade(tens, ones, answer) do
    new(
      "Trade 1 ten for 10 ones. #{answer} still make #{tens * 10 + ones}.",
      {:traded, tens - 1, ones + 10}
    )
  end

  def made_from(shape, pieces),
    do: new("Put #{pieces} together like this to make the #{shape}.", {:made, shape, pieces})

  def pencils(rows, answer, word) do
    side = if word == "longest", do: "furthest", else: "least far"

    new(
      "They all start at the same place. Pencil #{answer} goes #{side}, so it's the #{word}.",
      {:pencils, rows, answer}
    )
  end

  def ruler(length, unit) do
    answer = round(length)

    text =
      if answer == length,
        do: "The pencil starts at 0 and ends at #{answer}. It's #{answer} #{unit} long.",
        else: "The pencil ends closest to #{answer}. It's about #{answer} #{unit} long."

    new(text, {:ruler, length, unit, answer})
  end

  def parts(shape, 2),
    do: new("2 equal parts are called halves. Each part is one half.", {:parts, shape, 2, 1})

  def parts(shape, 3),
    do: new("3 equal parts are called thirds. Each part is one third.", {:parts, shape, 3, 1})

  def parts(shape, 4),
    do: new("4 equal parts are called fourths. Each part is one fourth.", {:parts, shape, 4, 1})

  def biggest_part(shape) do
    new(
      "Fewer pieces means bigger pieces. One half is the biggest.",
      {:parts, shape, 2, 1}
    )
  end

  def half_of_four(shape) do
    new("Half of 4 pieces is 2 pieces. 2 and 2 make 4.", {:parts, shape, 4, 2})
  end

  def chart(text, picture), do: new(text, picture)

  def objects(emoji, name, n),
    do: new("Count each one once. There are #{n} #{name}.", {:objects, emoji, n, true})

  def position(line, index, animal, positions) do
    words = Enum.map(positions, &String.downcase/1)
    animal = String.downcase(animal)

    new(
      "Start at the flag: #{Enum.join(words, ", ")}. The #{animal} is #{List.last(words)}.",
      {:line_up, line, index}
    )
  end

  def cubes(n), do: new("Count the cubes. The pencil is #{n} cubes long.", {:cubes, n, true})

  def perimeter(long, short) do
    new(
      "Add all 4 sides: #{long} + #{short} + #{long} + #{short} = #{2 * (long + short)}.",
      {:perimeter, long, short}
    )
  end

  def groups(emoji, groups, size) do
    sum = List.duplicate(size, groups) |> Enum.join(" + ")
    new("#{groups} groups of #{size}: #{sum} = #{groups * size}.", {:groups, emoji, groups, size})
  end

  def pairs(2), do: new("2 makes 1 pair with none left over, so it's even.", {:pairs, 2})

  def pairs(n) when rem(n, 2) == 0,
    do: new("#{n} makes #{div(n, 2)} pairs with none left over, so it's even.", {:pairs, n})

  def pairs(n), do: new("#{n} makes pairs with 1 left over, so it's odd.", {:pairs, n})

  def round(n, answer, other) do
    text =
      if rem(n, 10) == 5,
        do: "#{n} is right in the middle, so go up to #{answer}.",
        else: "#{n} is closer to #{answer} than to #{other}."

    new(text, {:marks, min(answer, other), max(answer, other), [n, answer], answer})
  end

  def hundred_step(from, to) do
    word = if to > from, do: "more", else: "less"

    new(
      "The hundreds digit changes from #{div(from, 100)} to #{div(to, 100)}. The tens and ones stay the same, " <>
        "so 100 #{word} is #{to}.",
      {:jumps, [from, to]}
    )
  end

  def quarter_hour(clock_hour, 15, words, hour) do
    new(
      "A quarter of an hour is 15 minutes. #{String.capitalize(words)} #{hour} is #{clock_hour}:15.",
      {:clock, clock_hour, 15}
    )
  end

  def quarter_hour(clock_hour, 45, words, hour) do
    new(
      "15 minutes before #{hour}:00 is #{clock_hour}:45. That's #{words} #{hour}.",
      {:clock, clock_hour, 45}
    )
  end

  @doc "Shapes to name from a picture, in the same form as `first_grade_shapes/1`."
  def kindergarten_shapes do
    [
      name("Triangle", ~w(Square Circle Rectangle), "It has 3 sides, so it's a triangle."),
      name("Square", ~w(Triangle Circle Sphere), "It has 4 sides, all the same length."),
      name("Rectangle", ~w(Triangle Circle Cone), "It has 2 long sides and 2 short sides."),
      name("Circle", ~w(Triangle Square Rectangle), "It's round, with no corners.")
    ]
  end

  @doc "Second grade shape questions, in the same form as `first_grade_shapes/1`."
  def second_grade_shapes(1) do
    [
      name("Pentagon", ~w(Hexagon Octagon Triangle), "Count the sides: 5. It's a pentagon."),
      name("Hexagon", ~w(Pentagon Octagon Square), "Count the sides: 6. It's a hexagon."),
      name("Octagon", ~w(Pentagon Hexagon Square), "Count the sides: 8. It's an octagon."),
      name("Square", ~w(Pentagon Triangle Hexagon), "It has 4 sides, all the same length."),
      name("Triangle", ~w(Pentagon Square Hexagon), "It has 3 sides, so it's a triangle.")
    ]
  end

  def second_grade_shapes(2) do
    [
      {"How many sides does a pentagon have?", "5", ~w(4 6 8), nil, shape_text("pentagon", 5)},
      {"How many sides does a hexagon have?", "6", ~w(4 5 8), nil, shape_text("hexagon", 6)},
      {"How many sides does an octagon have?", "8", ~w(5 6 7), nil, shape_text("octagon", 8)},
      {"How many vertices does a triangle have?", "3", ~w(2 4 6), nil, vertices("triangle", 3)},
      {"How many vertices does a rectangle have?", "4", ~w(2 3 5), nil, vertices("rectangle", 4)},
      {"How many vertices does a pentagon have?", "5", ~w(4 6 8), nil, vertices("pentagon", 5)}
    ]
  end

  def second_grade_shapes(3) do
    [
      {"Which shape has 4 equal sides and 4 square corners?", "Square",
       ~w(Rectangle Pentagon Triangle), nil,
       new("A square has 4 equal sides.", {:shape, "square"})},
      {"Which shape has 2 more sides than a square?", "Hexagon", ~w(Pentagon Octagon Triangle),
       nil, new("A square has 4 sides. 4 + 2 = 6, so it's a hexagon.", {:shape, "hexagon"})},
      {"Which shape has 1 more side than a square?", "Pentagon", ~w(Hexagon Octagon Triangle),
       nil, new("A square has 4 sides. 4 + 1 = 5, so it's a pentagon.", {:shape, "pentagon"})},
      {"Which shape has no straight sides?", "Circle", ~w(Triangle Octagon Square), nil,
       new("A circle is curved all the way around.", {:shape, "circle"})},
      {"How many lines of symmetry does a square have?", "4", ~w(1 2 3), nil,
       new("You can fold a square in half 4 ways so both sides match.", {:symmetry, "square"})},
      {"How many lines of symmetry does this rectangle have?", "2", ~w(1 3 4),
       {:plain_shape, "rectangle"},
       new("You can fold it in half 2 ways so both sides match.", {:symmetry, "rectangle"})}
    ]
  end

  defp vertices(shape, count) do
    new(
      "Vertices are corners. Count the dots: #{Enum.join(1..count, ", ")}.",
      {:shape, shape}
    )
  end

  @doc """
  First grade shape questions, limited to the shapes in Florida's standards, as
  `{question, answer, wrong answers, picture, explanation}`.
  """
  def first_grade_shapes(1) do
    [
      name("Triangle", ~w(Square Circle Rectangle), "It has 3 sides, so it's a triangle."),
      name("Square", ~w(Triangle Circle Hexagon), "All 4 sides are the same. It's a square."),
      name("Rectangle", ~w(Triangle Circle Hexagon), "It has 2 long sides and 2 short sides."),
      name("Circle", ~w(Triangle Square Rectangle), "It's round, with no corners."),
      name("Hexagon", ~w(Triangle Square Rectangle), "Count the sides: 6. It's a hexagon."),
      {"How many sides does a triangle have?", "3", ~w(2 4 5), nil, shape_text("triangle", 3)},
      {"How many sides does a rectangle have?", "4", ~w(2 3 6), nil, shape_text("rectangle", 4)}
    ]
  end

  def first_grade_shapes(2) do
    [
      name("Trapezoid", ~w(Triangle Hexagon Square), "It has 4 sides, and the top is shorter."),
      name("Semicircle", ~w(Circle Triangle Trapezoid), "It's half of a circle: a semicircle."),
      solid("a ball", "Sphere", ~w(Cube Cone Cylinder), "It's round every way.", "⚽"),
      solid(
        "a can of soup",
        "Cylinder",
        ~w(Sphere Cube Cone),
        "It has a circle at each end.",
        "🥫"
      ),
      solid("an ice cream cone", "Cone", ~w(Sphere Cube Cylinder), "It ends in a point.", "🍦"),
      solid("a number cube", "Cube", ~w(Sphere Cone Cylinder), "All its sides are squares.", "🎲"),
      solid(
        "a cereal box",
        "Rectangular prism",
        ~w(Sphere Cone Cylinder),
        "Its sides are rectangles.",
        "📦"
      )
    ]
  end

  def first_grade_shapes(3) do
    [
      {"How many sides does a hexagon have?", "6", ~w(4 5 8), nil, shape_text("hexagon", 6)},
      {"How many sides does a trapezoid have?", "4", ~w(3 5 6), nil, shape_text("trapezoid", 4)},
      {"How many faces does a cube have?", "6", ~w(4 8 12), nil,
       new("Top, bottom, and 4 around the middle. That's 6 faces.", {:emoji, "🎲"})},
      {"You put 2 squares side by side. What shape do you make?", "Rectangle",
       ~w(Triangle Circle Hexagon), nil,
       new("2 squares side by side make a rectangle.", {:parts, "rectangle", 2, 0})},
      {"You cut a circle in half. What shape is each part?", "Semicircle",
       ~w(Triangle Square Circle), nil,
       new("Half of a circle is a semicircle.", {:shape, "semicircle"})},
      {"You cut a square from corner to corner. What shape is each part?", "Triangle",
       ~w(Square Circle Rectangle), nil,
       new("Each part has 3 sides, so it's a triangle.", {:shape, "triangle"})},
      {"Which solid shape has no flat faces?", "Sphere", ~w(Cube Cone Cylinder), nil,
       new("A sphere is round every way, like a ball.", {:emoji, "⚽"})}
    ]
  end

  defp name(answer, wrong, text) do
    shape = String.downcase(answer)
    {"What is this shape?", answer, wrong, {:plain_shape, shape}, new(text, {:shape, shape})}
  end

  defp solid(thing, answer, wrong, text, emoji) do
    explanation = new("#{text} That's a #{String.downcase(answer)}.", {:emoji, emoji})
    {"Which solid shape does #{thing} look like?", answer, wrong, nil, explanation}
  end

  defp shape_text(shape, sides) do
    new("Count the sides: #{Enum.join(1..sides, ", ")}.", {:shape, shape})
  end

  def coin(coin, value), do: new("A #{coin} is worth #{value}¢.", {:coins, [value]})

  def dollar(coin, count) do
    value = @coins[coin]

    new(
      "A #{coin} is #{value}¢. It takes #{count} of them to make 100¢, which is one dollar.",
      {:coins, List.duplicate(value, count)}
    )
  end

  def coin_values(coins),
    do: Enum.flat_map(coins, fn {count, coin} -> List.duplicate(@coins[coin], count) end)

  @doc "The value of a list of coins, such as `[{2, \"dime\"}, {3, \"penny\"}]`."
  def coins(coins) do
    parts =
      Enum.map_join(coins, " ", fn {count, coin} ->
        "#{coin_count(count, coin)} #{if count == 1, do: "is", else: "are"} #{count * @coins[coin]}¢."
      end)

    total = coins |> Enum.map(fn {count, coin} -> count * @coins[coin] end) |> Enum.sum()
    new("#{parts} Together, that's #{total}¢.", {:coins, coin_values(coins)})
  end

  def coin_count(1, coin), do: "1 #{coin}"
  def coin_count(n, "penny"), do: "#{n} pennies"
  def coin_count(n, coin), do: "#{n} #{coin}s"

  def clock(hour, 0) do
    new(
      "The short red hand points to #{hour}. The long blue hand is on 12, so it's exactly #{hour}:00.",
      {:clock, hour, 0}
    )
  end

  def clock(hour, minute) do
    minutes =
      if minute == 30,
        do: "The long blue hand is on 6. That's halfway around: 30 minutes.",
        else: "Count by 5s from 12 to the long blue hand: #{minute} minutes."

    minute_text = minute |> to_string() |> String.pad_leading(2, "0")

    new(
      "#{minutes} The short red hand hasn't reached #{rem(hour, 12) + 1} yet, so it's #{hour}:#{minute_text}.",
      {:clock, hour, minute}
    )
  end

  # 243 is [200, 40, 3]
  defp place_values(n),
    do:
      Enum.reject(
        [div(n, 100) * 100, n |> rem(100) |> div(10) |> Kernel.*(10), rem(n, 10)],
        &(&1 == 0)
      )

  defp list(numbers), do: Enum.join(numbers, ", ")

  defp new(text, picture), do: %{text: text, picture: picture}

  defp line(from, to), do: {:line, 0, if(max(from, to) > 10, do: 20, else: 10), from, to}

  defp tens_and_ones(n) do
    [{div(n, 10), "ten"}, {rem(n, 10), "one"}]
    |> Enum.map_join(" and ", fn
      {1, word} -> "1 #{word}"
      {count, word} -> "#{count} #{word}s"
    end)
  end
end
