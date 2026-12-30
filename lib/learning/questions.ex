defmodule Learning.Questions do
  @moduledoc """
  What the math and reading checks have in common: which questions they ask, and
  how answers with several parts are written down.
  """

  alias Learning.Questions.{FirstGradeReading, Math}

  @grades %{"math" => ~w(kindergarten first second), "reading" => ~w(first)}

  @doc "The grades that have a check in a subject."
  def grades(subject), do: Map.fetch!(@grades, subject)

  def skills(subject, grade), do: module(subject).skills(grade)

  @doc "The skill for each question in a check, in order."
  def check_plan(subject, grade), do: module(subject).check_plan(grade)

  @doc "A question that isn't in `seen`, unless there are none left."
  def new_question(subject, skill, grade, level, seen),
    do: module(subject).new_question(skill, grade, level, seen)

  defp module("math"), do: Math
  defp module("reading"), do: FirstGradeReading

  @doc "Joins the answers to a pick-all question, the same way whatever order they're picked in."
  def join_answers(picks) do
    {last, rest} = picks |> Enum.sort() |> List.pop_at(-1)
    if rest == [], do: last, else: "#{Enum.join(rest, ", ")} and #{last}"
  end

  @doc "Writes down which bin each detail went in."
  def sorted_answer(placed),
    do: placed |> Enum.sort() |> Enum.map_join("; ", fn {d, bin} -> "#{d}: #{bin}" end)

  @doc "The bin that each detail belongs in."
  def right_bins(%{bins: _, answer: answer}) do
    for part <- String.split(answer, "; "), into: %{} do
      [detail, bin] = String.split(part, ": ")
      {detail, bin}
    end
  end

  @doc "The options to pick for a question's answer. There's only one unless it's pick-all."
  def right_answers(%{multiple: true} = question),
    do: String.split(question.answer, [", ", " and "])

  def right_answers(question), do: [question.answer]

  @doc "Every answer a child could give. Pick-all questions need at least two picks."
  def possible_answers(%{multiple: true, options: options}),
    do: for(picks <- subsets(options), length(picks) >= 2, do: join_answers(picks))

  def possible_answers(%{bins: bins, options: options}) do
    options
    |> Enum.reduce([%{}], fn option, all ->
      for placed <- all, bin <- bins, do: Map.put(placed, option, bin)
    end)
    |> Enum.map(&sorted_answer/1)
  end

  def possible_answers(%{options: options}), do: options

  defp subsets([]), do: [[]]

  defp subsets([first | rest]) do
    rest = subsets(rest)
    rest ++ Enum.map(rest, &[first | &1])
  end
end
