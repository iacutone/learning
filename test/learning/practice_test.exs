defmodule Learning.PracticeTest do
  use Learning.DataCase

  import Learning.AccountsFixtures

  alias Learning.Practice
  alias Learning.Practice.{Answer, Session}

  # Answers every question; `picker` chooses from the question.
  defp finish(session, picker) do
    case Practice.next_question(session) do
      nil -> session
      q -> session |> Practice.answer_question(q.position, picker.(q)) |> finish(picker)
    end
  end

  defp right(q), do: q.answer
  defp unknown(_q), do: nil

  describe "the math check" do
    test "asks different questions, following the plan for the grade" do
      for grade <- ~w(kindergarten first second) do
        session = grade |> Practice.start_check(nil) |> finish(&right/1)
        plan = Learning.Questions.Math.check_plan(grade)

        assert session.completed_at
        assert Enum.map(session.answers, & &1.skill) == plan

        assert session.answers |> Enum.uniq_by(&{&1.question, &1.answer}) |> length() ==
                 length(plan)
      end
    end

    test "gets harder after right answers and easier after wrong ones" do
      levels = fn session -> for a <- session.answers, a.skill == "addition", do: a.level end

      assert "first" |> Practice.start_check(nil) |> finish(&right/1) |> levels.() == [2, 3, 3, 3]

      assert "first" |> Practice.start_check(nil) |> finish(&unknown/1) |> levels.() == [
               2,
               1,
               1,
               1
             ]
    end

    test "gives the same question again after a reconnect" do
      session = Practice.start_check("second", nil)
      question = Practice.next_question(session)
      assert Practice.next_question(Practice.get_session(session.id, nil)) == question
    end

    test "ignores repeated, stale and made-up answers" do
      session = Practice.start_check("first", nil)
      q = Practice.next_question(session)

      assert Practice.answer_question(session, 1, "not an option").answers == []
      assert [_] = Practice.answer_question(session, 1, q.answer).answers
      assert [%{correct: true}] = Practice.answer_question(session, 1, nil).answers
      assert [_] = Practice.answer_question(session, 5, nil).answers
    end

    test "records the mistake behind a wrong answer" do
      session = Practice.start_check("second", nil)
      q = Practice.next_question(session)
      {option, mistake} = Enum.at(q.mistakes, 0)

      assert [%{correct: false, picked: ^option, mistake: ^mistake}] =
               Practice.answer_question(session, 1, option).answers
    end
  end

  describe "practice after a check" do
    # A finished check that only misses the given skills
    defp check_missing(skills, user \\ nil) do
      "first"
      |> Practice.start_check(user)
      |> finish(&if(&1.type in skills, do: nil, else: &1.answer))
    end

    test "is mostly the weak skills, starting and ending with a solid one" do
      practice = ~w(time addition) |> check_missing() |> Practice.start_practice()

      assert length(practice.plan) == 10
      assert %{"time" => 4, "addition" => 4} = Enum.frequencies(practice.plan)
      refute List.first(practice.plan) in ~w(time addition)
      refute List.last(practice.plan) in ~w(time addition)
    end

    test "covers one weak skill, every skill, or no weak skills" do
      plan = fn missed -> Practice.start_practice(check_missing(missed)).plan end

      assert Enum.count(plan.(["time"]), &(&1 == "time")) == 6
      all = Learning.Questions.Math.skills("first")
      assert all |> plan.() |> Enum.uniq() |> length() == 3
      assert [] |> plan.() |> Enum.uniq() |> length() == 10
    end

    test "all right takes ten new questions" do
      check = check_missing(["time"])
      practice = check |> Practice.start_practice() |> finish(&right/1)

      assert practice.completed_at
      assert length(practice.answers) == 10

      keys = Enum.map(check.answers ++ practice.answers, &Learning.Questions.Math.key/1)
      assert Enum.uniq(keys) == keys
    end

    test "a miss brings one similar question, then moves on" do
      practice = ["time"] |> check_missing() |> Practice.start_practice()
      first = Practice.next_question(practice)
      assert %{slot: 1, retry: false} = first

      practice = Practice.answer_question(practice, 1, nil)
      again = Practice.next_question(practice)
      assert %{slot: 1, retry: true, position: 2} = again
      assert {again.type, again.level} == {first.type, first.level}
      refute again.question == first.question

      practice = Practice.answer_question(practice, 2, nil)
      assert %{slot: 2, retry: false} = Practice.next_question(practice)

      practice = finish(practice, &unknown/1)
      assert practice.completed_at
      assert length(practice.answers) == 20
    end

    test "moves up a level only after two right in a row" do
      practice = ["time"] |> check_missing() |> Practice.start_practice() |> finish(&right/1)

      assert for(a <- practice.answers, a.skill == "time", do: a.level) == [1, 1, 2, 2, 3, 3]
    end

    test "carries on with unfinished practice, then plans from the newest answers" do
      check = check_missing(["time"])
      practice = Practice.start_practice(check)
      assert Practice.start_practice(check).id == practice.id

      finish(practice, &if(&1.type == "time", do: &1.answer, else: nil))
      next = Practice.start_practice(check)
      refute next.id == practice.id
      assert Enum.count(next.plan, &(&1 == "time")) < 6
    end

    test "keeps a skill in focus until a level 3 question is right" do
      check = check_missing(~w(addition time word_problems))
      status = fn -> Map.new(Practice.current_results(check), &{&1.skill, &1.status}) end

      first = check |> Practice.start_practice() |> finish(&right/1)
      time = for a <- first.answers, a.skill == "time", do: a.level
      assert Enum.max(time) < 3
      assert status.()["time"] == :unsure

      # Start times are saved in whole seconds, so space the two practices out.
      earlier = DateTime.add(first.inserted_at, -60, :second)
      Repo.update_all(from(s in Session, where: s.id == ^first.id), set: [inserted_at: earlier])

      second = Practice.start_practice(check)
      assert "time" in second.plan
      finish(second, &right/1)
      assert status.()["time"] == :solid
    end

    test "a solid skill in a check always has a right answer at level 3" do
      plan = Learning.Questions.Math.check_plan("second")
      addition = for {"addition", index} <- Enum.with_index(plan), do: index + 1
      assert length(addition) == 4

      for wrong <- 0..4 do
        check =
          "second"
          |> Practice.start_check(nil)
          |> finish(&if(&1.position == Enum.at([0 | addition], wrong), do: nil, else: &1.answer))

        assert Enum.all?(Practice.current_results(check), &(&1.status == :solid))
      end
    end

    test "a miss lowers the level only if the similar question is missed too" do
      levels = fn retry ->
        practice = ["time"] |> check_missing() |> Practice.start_practice()
        # Right until level 2, then one miss, answered or missed again
        practice = finish_until(practice, &(&1.type == "time" and &1.level == 2))
        missed = Practice.next_question(practice)
        practice = Practice.answer_question(practice, missed.position, nil)
        again = Practice.next_question(practice)
        practice = Practice.answer_question(practice, again.position, retry.(again))
        practice = finish_until(practice, &(&1.type == "time"))
        [again.level, Practice.next_question(practice).level]
      end

      assert levels.(&right/1) == [2, 2]
      assert levels.(&unknown/1) == [2, 1]
    end

    defp finish_until(session, stop?) do
      q = Practice.next_question(session)

      if stop?.(q),
        do: session,
        else: session |> Practice.answer_question(q.position, q.answer) |> finish_until(stop?)
    end

    test "works for checks from before a skill was added" do
      check = check_missing(["time"])
      Repo.delete_all(from a in Answer, where: a.session_id == ^check.id and a.skill == "data")

      refute "data" in Enum.map(Practice.current_results(check), & &1.skill)
      assert length(Practice.start_practice(check).plan) == 10
    end

    test "records hints" do
      practice = ["time"] |> check_missing() |> Practice.start_practice()
      q = Practice.next_question(practice)
      assert [%{hint_used: true}] = Practice.answer_question(practice, 1, q.answer, true).answers
    end

    test "is private, and is claimed along with its check" do
      [owner, other] = [user_fixture(), user_fixture()]
      saved = ["time"] |> check_missing(owner) |> Practice.start_practice()
      refute Practice.get_session(saved.id, nil)
      refute Practice.get_session(saved.id, other)

      check = check_missing(["time"])
      practice = Practice.start_practice(check)
      Practice.claim_session(check.id, owner)
      refute Practice.get_session(practice.id, nil)
      assert Practice.get_session(practice.id, owner)
    end
  end

  describe "who can see a session" do
    test "saved sessions are private to their owner" do
      owner = user_fixture()
      session = Practice.start_check("first", owner)

      assert Practice.get_session(session.id, owner)
      refute Practice.get_session(session.id, user_fixture())
      refute Practice.get_session(session.id, nil)
      refute Practice.get_session("nonsense", nil)
    end

    test "a guest's session can be claimed once" do
      [first, second] = [user_fixture(), user_fixture()]
      session = Practice.start_check("first", nil)

      Practice.claim_session(session.id, first)
      Practice.claim_session(session.id, second)
      assert Repo.get!(Session, session.id).user_id == first.id
    end

    test "old guest sessions are deleted, saved ones are kept" do
      old = DateTime.add(DateTime.utc_now(:second), -31, :day)
      guest = Practice.start_check("first", nil)
      Practice.answer_question(guest, 1, nil)
      saved = Practice.start_check("first", user_fixture())
      Repo.update_all(Session, set: [inserted_at: old])

      new = Practice.start_check("first", nil)

      ids = Session |> Repo.all() |> Enum.map(& &1.id) |> Enum.sort()
      assert ids == Enum.sort([saved.id, new.id])
      assert Repo.aggregate(Answer, :count) == 0
    end
  end

  test "skill_results/1 sorts skills into solid, shaky and unsure" do
    answers = fn skill, right, wrong, mistake ->
      List.duplicate(%Answer{skill: skill, correct: true}, right) ++
        List.duplicate(%Answer{skill: skill, correct: false, mistake: mistake}, wrong)
    end

    results =
      Practice.skill_results(
        answers.("a", 3, 1, "counting_slip") ++
          answers.("b", 2, 2, "forgot_to_carry") ++
          answers.("c", 1, 3, nil) ++ answers.("d", 1, 0, nil) ++ answers.("e", 2, 0, nil)
      )

    assert [
             %{skill: "a", status: :solid, mistake: nil},
             %{skill: "b", status: :unsure, mistake: "forgot_to_carry"},
             %{skill: "c", status: :shaky, mistake: nil},
             %{skill: "d", status: :unsure},
             %{skill: "e", status: :solid}
           ] = results
  end

  test "season/1 follows the school year" do
    assert Practice.season(~D[2026-08-20]) == "Fall 2026-27"
    assert Practice.season(~D[2026-12-29]) == "Winter 2026-27"
    assert Practice.season(~D[2027-01-15]) == "Winter 2026-27"
    assert Practice.season(~D[2027-05-10]) == "Spring 2026-27"
    assert Practice.season(~D[2099-09-01]) == "Fall 2099-00"
  end
end
