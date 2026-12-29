defmodule Learning.Questions.Explain do
  @moduledoc """
  Short explanations shown after a miss, each with a picture to draw.

  Pictures are data, drawn by `LearningWeb.PictureComponents`:

    * `{:line, min, max, from, to}` - a number line with one jump
    * `{:marks, min, max, numbers, answer}` - a number line with dots
    * `{:jumps, points}` - an open number line, not to scale
    * `{:blocks, numbers}` - hundreds, tens and ones blocks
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

  @doc "The value of a list of coins, such as `[{2, \"dime\"}, {3, \"penny\"}]`."
  def coins(coins) do
    parts =
      Enum.map_join(coins, " ", fn {count, coin} ->
        "#{coin_count(count, coin)} #{if count == 1, do: "is", else: "are"} #{count * @coins[coin]}¢."
      end)

    total = coins |> Enum.map(fn {count, coin} -> count * @coins[coin] end) |> Enum.sum()
    values = Enum.flat_map(coins, fn {count, coin} -> List.duplicate(@coins[coin], count) end)
    new("#{parts} Together, that's #{total}¢.", {:coins, values})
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
