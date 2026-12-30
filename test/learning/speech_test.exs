defmodule Learning.SpeechTest do
  use ExUnit.Case, async: true

  alias Learning.Questions.Math
  alias Learning.Speech

  test "says symbols as words" do
    for {written, spoken} <- [
          {"10 - ? = 4", "10 minus what number equals 4"},
          {"62 + 19 = 56 + ?", "62 plus 19 equals 56 plus what number"},
          {"? + 5 = 8", "what number plus 5 equals 8"},
          {"What is 5 + 3?", "What is 5 plus 3?"},
          {"8, 9, __, 11", "8, 9, blank, 11"},
          {"38 > 21.", "38 is greater than 21."},
          {"3 < 5", "3 is less than 5"},
          {"A penny is 1¢ and 61¢ is more.", "A penny is 1 cent and 61 cents is more."},
          {"It's 7:15, not 5:00 or 2:05.", "It's 7 15, not 5 o'clock or 2 oh 5."},
          {"Count by 5s: 65, 70, 75.", "Count by fives: 65, 70, 75."},
          {"3 groups of 3: 3 + 3 + 3 = 9.", "3 groups of 3: 3 plus 3 plus 3 equals 9."}
        ] do
      assert Speech.say(written) == spoken
    end
  end

  test "reads answers that are words" do
    question = %{question: "What is this shape?", options: ["Circle", "One half"]}
    assert Speech.question(question) == ["What is this shape?", "Circle", "One half"]
  end

  test "doesn't give away numbers or signs" do
    for options <- [["457", "475"], ["<", ">", "="], ["5¢", "10¢"], ["7:15", "3:35"]] do
      assert Speech.question(%{question: "Which one?", options: options}) == ["Which one?"]
    end
  end

  test "says signs in an explanation" do
    question = %{answer: ">", explain: %{text: "38 is more than 21: 38 > 21."}}

    assert Speech.explanation(question) ==
             ["It's greater than. 38 is more than 21: 38 is greater than 21."]
  end

  test "reads answers that are equations, but not pictures" do
    question = %{question: "Which equation is false?", options: ["5 + 3 = 9", "8 = 7 + 1"]}

    assert Speech.question(question) ==
             ["Which equation is false?", "5 plus 3 equals 9", "8 equals 7 plus 1"]

    pictures = Map.put(question, :option_pictures, %{})
    assert Speech.question(pictures) == ["Which equation is false?"]
  end

  test "names the rows of a chart" do
    question = %{
      question: "How many children picked fish?",
      options: ["1", "2"],
      picture: {:tally, [{"cats", 1}, {"dogs", 3}, {"fish", 2}]}
    }

    assert Speech.question(question) ==
             [
               "From top to bottom, the chart shows cats, dogs and fish. How many children picked fish?"
             ]
  end

  test "every math question, hint and explanation can be spoken" do
    for grade <- ~w(kindergarten first second),
        skill <- Math.skills(grade),
        level <- 1..3,
        _ <- 1..20 do
      question = Math.generate(skill, grade, level)
      spoken = Speech.question(question)
      texts = [Speech.say(question.hint), hd(Speech.explanation(question)) | spoken]

      for text <- texts, do: refute(text =~ ~r/[_+=<>¢]| - |\d:\d|\ds\b| \?/u, text)
      if skill == "data", do: assert(hd(spoken) =~ "the chart shows")
    end
  end
end
