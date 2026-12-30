defmodule Learning.Speech do
  @moduledoc """
  Words for the read-aloud button to say.

  Voices skip or misread symbols, so "10 - __ = 4" becomes
  "10 minus blank equals 4", and "5 + ? = 8" becomes "5 plus what number equals 8".
  """

  @signs %{"<" => "less than", ">" => "greater than", "=" => "equals"}
  @skips %{"2" => "twos", "5" => "fives", "10" => "tens", "100" => "hundreds"}

  @doc """
  What to say for a question: the question itself, then each answer.

  Words and equations are read. Reading "457" or ">" aloud would give away
  questions about reading numbers and signs, and pictures speak for themselves.
  """
  def question(%{say_word: word}),
    do: ["Listen to this word: #{word}. Which word do you hear? #{word}."]

  # A list inside the list is said before the answers, one part at a time.
  def question(%{read_passages: true, passages: passages} = question) do
    lines = for text <- passages, line <- [text.title | text.lines], line != "", do: say(line)
    [text | answers] = question |> Map.drop([:read_passages, :passages]) |> question()
    [lines ++ [text] | answers]
  end

  def question(question) do
    text = chart_rows(question[:picture]) <> say(question.question)
    text = if read_first?(question), do: "First, read the words in the box. #{text}", else: text

    if read_options?(question),
      do: [text | Enum.map(question.options, &say/1)],
      else: [text]
  end

  # Most stories and sentences aren't read aloud, because reading them is the test.
  defp read_first?(%{passages: passages}), do: Enum.any?(passages, &(&1.lines != []))
  defp read_first?(_question), do: false

  defp read_options?(%{read_options: read?}), do: read?
  defp read_options?(%{option_pictures: _}), do: false

  defp read_options?(question),
    do: Enum.all?(question.options, &(&1 =~ ~r/[a-z]{2}|\d [+-] |^\? /i))

  @doc "What to say after a miss."
  def explanation(%{bins: _} = question), do: [say(question.explain.text)]

  def explanation(%{read_options: _, answer: answer} = question),
    do: [say("The answer is: #{String.trim_trailing(answer, ".")}. #{question.explain.text}")]

  def explanation(question) do
    answer = @signs[question.answer] || question.answer
    [say("It's #{answer}. #{question.explain.text}")]
  end

  @doc "Turns written math into words."
  def say(text) do
    text
    |> replace(~r/_{2,}/, "blank")
    |> replace(~r/(^|[=+-] |[:,] | and )\?(?= [=+-]|$|[ .,])/, fn _, before ->
      before <> "what number"
    end)
    |> replace(~r/\b(\d+)s\b/, fn all, n -> @skips[n] || all end)
    |> replace(~r/\b(\d{1,2}):(\d\d)\b/, fn _, hour, minute -> time(hour, minute) end)
    |> replace(~r/\b(\d+)¢/u, fn _, n -> if n == "1", do: "1 cent", else: "#{n} cents" end)
    |> replace(~r/ \+ /, " plus ")
    |> replace(~r/ - /, " minus ")
    |> replace(~r/ = /, " equals ")
    |> replace(~r/ < /, " is less than ")
    |> replace(~r/ > /, " is greater than ")
  end

  defp replace(text, pattern, with), do: Regex.replace(pattern, text, with)

  defp time(hour, "00"), do: "#{hour} o'clock"
  defp time(hour, "0" <> minute), do: "#{hour} oh #{minute}"
  defp time(hour, minute), do: "#{hour} #{minute}"

  # A child who can't read yet needs to know which row is which.
  defp chart_rows({:pictograph, _emoji, rows}), do: chart_rows({:tally, rows})

  defp chart_rows({chart, rows}) when chart in [:tally, :bar_graph] do
    {last, names} = rows |> Enum.map(&elem(&1, 0)) |> List.pop_at(-1)
    "From top to bottom, the chart shows #{Enum.join(names, ", ")} and #{last}. "
  end

  defp chart_rows(_picture), do: ""
end
