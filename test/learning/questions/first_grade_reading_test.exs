defmodule Learning.Questions.FirstGradeReadingTest do
  use ExUnit.Case, async: true

  alias Learning.{Questions, Speech}
  alias Learning.Questions.FirstGradeReading, as: Reading

  defp all do
    for skill <- Reading.skills("first"),
        level <- 1..3,
        question <- Reading.bank(skill, level),
        do: {skill, level, question}
  end

  test "every question is well formed" do
    for {_, _, q} <- all() do
      assert length(q.options) in 3..4, inspect(q)
      assert Enum.uniq(q.options) == q.options, inspect(q)
      assert Enum.count(Questions.possible_answers(q), &(&1 == q.answer)) == 1, inspect(q)
      assert q.hint != "" and q.explain.text != ""

      if pictures = q[:option_pictures],
        do: assert(Enum.sort(Map.keys(pictures)) == Enum.sort(q.options))
    end
  end

  test "there are enough different questions for a check and practice" do
    for {{skill, level}, questions} <- Enum.group_by(all(), fn {s, l, _} -> {s, l} end) do
      keys = Enum.map(questions, fn {_, _, q} -> {q.question, q.answer} end)
      assert keys == Enum.uniq(keys), "#{skill} #{level} repeats a question"
      enough = if skill in ~w(phonics vocabulary sentences stories facts), do: 15, else: 7
      assert length(keys) >= enough, "#{skill} #{level} has #{length(keys)}"
    end
  end

  test "the check has as many questions as Star Early Literacy" do
    plan = Reading.check_plan("first")
    assert length(plan) == 27
    assert Enum.sort(Enum.uniq(plan)) == Enum.sort(Reading.skills("first"))
  end

  test "new_question avoids questions already seen" do
    seen =
      Enum.reduce(1..7, [], fn _, seen ->
        q = Reading.new_question("stories", "first", 1, seen)
        [{q.question, q.answer} | seen]
      end)

    assert length(Enum.uniq(seen)) == 7
  end

  test "new_question repeats the one seen longest ago when none are left" do
    [oldest | rest] =
      for q <- Enum.shuffle(Reading.bank("stories", 1)), do: {q.question, q.answer}

    # The oldest one was also seen most recently, so the next oldest comes back.
    q = Reading.new_question("stories", "first", 1, [oldest | rest] ++ [oldest])
    assert {q.question, q.answer} == hd(rest)
  end

  test "poems have the number of stanzas in the answer" do
    counted =
      for {_, _, %{question: "How many stanzas" <> _} = q} <- all() do
        [poem] = q.passages

        stanzas =
          poem.lines |> Enum.chunk_by(&(&1 == "")) |> Enum.reject(&(&1 == [""])) |> length()

        assert q.answer == to_string(stanzas)
      end

    assert length(counted) == 3
  end

  test "marked lines are in the text" do
    for {_, _, %{evidence: lines, passages: [text]}} <- all(), line <- lines do
      assert Enum.at(text.lines, line) not in [nil, ""]
    end
  end

  test "sentences picked from a text are in it, and the right one is marked" do
    picked =
      for {"stories", _, %{passages: [text], evidence: lines} = q} <- all(),
          q.answer in text.lines do
        assert Enum.all?(q.options, &(&1 in text.lines)), inspect(q)
        assert Enum.map(lines, &Enum.at(text.lines, &1)) == [q.answer]
      end

    assert length(picked) == 8
  end

  test "a word to listen for is said, but not written in the question" do
    heard = for {"phonics", _, %{say_word: word} = q} <- all(), do: {word, q}
    assert length(heard) == 30

    for {word, q} <- heard do
      assert word == q.answer
      refute q.question =~ word
      assert [spoken] = Speech.question(q)
      assert spoken =~ word
    end
  end

  test "words that finish a sentence leave no blank" do
    for {"sentences", _, q} <- all() do
      assert [%{lines: [sentence]}] = q.passages
      assert sentence |> String.split("___") |> length() == 2
    end
  end

  # Finds each detail in the texts themselves
  test "sorted details belong where the texts put them" do
    sorted =
      for {_, _, %{bins: [first, both, second]} = q} <- all() do
        [a, b] = Enum.map(q.passages, &Enum.join(&1.lines, " "))

        for {detail, bin} <- Questions.right_bins(q) do
          expected =
            case {a =~ detail, b =~ detail} do
              {true, true} -> both
              {true, false} -> first
              {false, true} -> second
            end

          assert bin == expected, detail
        end
      end

    assert length(sorted) == 5
  end

  test "listening questions read the story, then the question, then the answers" do
    for {"listening", _, q} <- all() do
      [text] = q.passages
      [first | answers] = Speech.question(q)
      assert first == [text.title | text.lines] ++ [q.question]
      assert answers == if(q[:option_pictures], do: [], else: q.options)
    end
  end

  test "reading aloud doesn't read what the child should read" do
    for {skill, _, q} <- all(), skill != "listening" do
      spoken = Speech.question(Map.put(q, :type, skill))
      if skill in ~w(phonics sentences), do: assert(length(spoken) == 1, inspect(spoken))

      for text <- q[:passages] || [], line <- text.lines, line != "" do
        refute Enum.any?(spoken, &(&1 =~ line)), line
      end
    end
  end
end
