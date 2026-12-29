defmodule Learning.PracticeTest do
  use Learning.DataCase

  import Learning.AccountsFixtures

  alias Learning.Practice
  alias Learning.Practice.{Answer, Session}

  # Answers every question; `picker` chooses from the question.
  defp finish(session, picker) do
    case Practice.next_question(session) do
      nil -> session
      q -> session |> Practice.answer_check(q.position, picker.(q)) |> finish(picker)
    end
  end

  defp right(q), do: q.answer
  defp unknown(_q), do: nil

  describe "the math check" do
    test "asks 20 different questions, four for each skill" do
      for grade <- ~w(kindergarten first second) do
        session = grade |> Practice.start_check(nil) |> finish(&right/1)

        assert session.completed_at
        assert session.answers |> Enum.uniq_by(&{&1.question, &1.answer}) |> length() == 20

        assert session.answers |> Enum.frequencies_by(& &1.skill) |> Map.values() == [
                 4,
                 4,
                 4,
                 4,
                 4
               ]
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

      assert Practice.answer_check(session, 1, "not an option").answers == []
      assert [_] = Practice.answer_check(session, 1, q.answer).answers
      assert [%{correct: true}] = Practice.answer_check(session, 1, nil).answers
      assert [_] = Practice.answer_check(session, 5, nil).answers
    end

    test "records the mistake behind a wrong answer" do
      session = Practice.start_check("second", nil)
      q = Practice.next_question(session)
      {option, mistake} = Enum.at(q.mistakes, 0)

      assert [%{correct: false, picked: ^option, mistake: ^mistake}] =
               Practice.answer_check(session, 1, option).answers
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
      Practice.answer_check(guest, 1, nil)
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
          answers.("c", 1, 3, nil) ++ answers.("d", 3, 0, nil)
      )

    assert [
             %{skill: "a", status: :solid, mistake: nil},
             %{skill: "b", status: :unsure, mistake: "forgot_to_carry"},
             %{skill: "c", status: :shaky, mistake: nil},
             %{skill: "d", status: :unsure}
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
