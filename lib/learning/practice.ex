defmodule Learning.Practice do
  @moduledoc """
  Saves what children answer and works out which skills need practice.

  A math or reading check asks two to four questions on each skill. Each skill starts at
  level 2 and moves up after a right answer and down after a wrong one.

  Practice after a check is ten questions, mostly on the weakest skills it found.
  """

  import Ecto.Query, warn: false

  alias Learning.Accounts.User
  alias Learning.Practice.{Answer, Session}
  alias Learning.Questions
  alias Learning.Questions.Math
  alias Learning.Repo

  @practice_length 10
  @guest_days 30

  def check_length(subject \\ "math", grade),
    do: subject |> Questions.check_plan(grade) |> length()

  def practice_length, do: @practice_length

  @doc "Starts a check. `user` is nil when nobody is signed in."
  def start_check(subject \\ "math", grade, user) do
    delete_old_guest_sessions()

    session =
      Repo.insert!(%Session{
        kind: "check",
        subject: subject,
        grade: grade,
        user_id: user && user.id
      })

    %{session | answers: []}
  end

  @doc """
  Gets a session with its answers.

  Only its owner can open a saved session. Anyone with the link can open a
  guest's, which has no personal details in it.
  """
  def get_session(id, user) do
    with {:ok, id} <- Ecto.UUID.cast(id),
         %Session{} = session <- Repo.get(Session, id),
         true <- session.user_id in [nil, user && user.id] do
      Repo.preload(session, :answers)
    else
      _ -> nil
    end
  end

  @doc """
  Starts practice on the weakest skills in a finished check, or returns the
  practice already under way.

  Earlier practice counts too, so the plan changes as a child improves.
  """
  def start_practice(%Session{kind: "check", completed_at: %DateTime{}} = check) do
    unfinished =
      from s in Session,
        where: s.check_id == ^check.id and is_nil(s.completed_at),
        order_by: [desc: s.inserted_at],
        limit: 1,
        preload: :answers

    Repo.one(unfinished) ||
      %{
        Repo.insert!(%Session{
          kind: "practice",
          subject: check.subject,
          grade: check.grade,
          user_id: check.user_id,
          check_id: check.id,
          plan: check |> current_results() |> plan()
        })
        | answers: []
      }
  end

  @doc """
  How each skill stands now, from the last four answers in a check and its practice.

  A skill is only solid once one of those is a right answer at the hardest level.
  The check's rules already guarantee that, but practice can start at level 1.
  """
  def current_results(%Session{kind: "check"} = check) do
    history = history(check.id)

    # Checks from before a skill was added have no answers for it.
    for skill <- Questions.skills(check.subject, check.grade),
        answers = history |> Enum.filter(&(&1.skill == skill)) |> Enum.take(-4),
        answers != [] do
      [result] = skill_results(answers)

      if result.status == :solid and not Enum.any?(answers, &(&1.correct and &1.level == 3)),
        do: %{result | status: :unsure},
        else: result
    end
  end

  @doc """
  The skill for each of ten questions: about eight on up to three weak skills,
  and the rest reviewing solid ones, starting and ending with one of those.
  """
  def plan(results) do
    weak =
      results
      |> Enum.reject(&(&1.status == :solid))
      |> Enum.sort_by(&(&1.right / &1.total))
      |> Enum.take(3)
      |> Enum.map(& &1.skill)

    solid = for %{status: :solid, skill: skill} <- results, do: skill

    review_slots =
      cond do
        weak == [] -> Enum.to_list(0..(@practice_length - 1))
        solid == [] -> []
        length(weak) == 1 -> [0, 3, 6, 9]
        true -> [0, 9]
      end

    {plan, _} =
      Enum.map_reduce(0..(@practice_length - 1), {weak, solid}, fn slot, {weak, solid} ->
        if slot in review_slots do
          [skill | rest] = solid
          {skill, {weak, rest ++ [skill]}}
        else
          [skill | rest] = weak
          {skill, {rest ++ [skill], solid}}
        end
      end)

    plan
  end

  # Every answer in a check and the practice that followed it, oldest first
  defp history(check_id) do
    Repo.all(
      from a in Answer,
        join: s in assoc(a, :session),
        where: s.id == ^check_id or s.check_id == ^check_id,
        order_by: [
          asc: not is_nil(s.check_id),
          asc: s.inserted_at,
          asc: s.id,
          asc: a.position
        ]
    )
  end

  @doc """
  The next question in a check or practice, or nil when it's finished.

  The same session and position always give the same question, so a child can
  refresh or reconnect without losing their place.

  In practice, a miss is followed by one similar question, marked `:retry`.
  """
  def next_question(%Session{completed_at: nil, kind: "check"} = session) do
    skill =
      session.subject |> Questions.check_plan(session.grade) |> Enum.at(length(session.answers))

    question(session, skill, check_level(session.answers, skill), session.answers)
  end

  def next_question(%Session{completed_at: nil, plan: [_ | _]} = session) do
    {slot, missed} = practice_progress(session)

    if skill = Enum.at(session.plan, slot) do
      history = history(session.check_id)
      level = if missed, do: missed.level, else: practice_level(history, skill)

      session
      |> question(skill, level, history)
      |> Map.merge(%{slot: slot + 1, retry: missed != nil})
    end
  end

  def next_question(%Session{}), do: nil

  defp question(session, skill, level, seen) do
    position = length(session.answers) + 1
    :rand.seed(:exsss, :erlang.phash2({session.id, position}))

    session.subject
    |> Questions.new_question(skill, session.grade, level, Enum.map(seen, &Math.key/1))
    |> Map.put(:position, position)
  end

  # How many planned questions are done, and the miss waiting for a second try
  defp practice_progress(session) do
    Enum.reduce(session.answers, {0, nil}, fn
      %{correct: true}, {slot, _missed} -> {slot + 1, nil}
      answer, {slot, nil} -> {slot, answer}
      _answer, {slot, _missed} -> {slot + 1, nil}
    end)
  end

  defp check_level(answers, skill) do
    case answers |> Enum.filter(&(&1.skill == skill)) |> List.last() do
      nil -> 2
      %{correct: true, level: level} -> min(level + 1, 3)
      %{level: level} -> max(level - 1, 1)
    end
  end

  # Gentler than the check: it takes two right in a row to move up.
  defp practice_level(answers, skill) do
    case answers |> Enum.filter(&(&1.skill == skill)) |> Enum.take(-2) do
      [%{correct: true, level: level}, %{correct: true, level: level}] -> min(level + 1, 3)
      [_, %{correct: false, level: level}] -> max(level - 1, 1)
      answers -> List.last(answers).level
    end
  end

  @doc """
  Saves the answer to the question at `position` and returns the updated session.

  Repeated clicks, stale tabs and options that weren't offered change nothing.
  """
  def answer_question(%Session{} = session, position, picked, hint_used \\ false) do
    session = Repo.preload(session, :answers, force: true)
    question = next_question(session)

    if question && question.position == position &&
         picked in [nil | Questions.possible_answers(question)] do
      answer = %{Answer.new(question, position, picked, hint_used) | session_id: session.id}

      # A second tab may have just saved the same position.
      Repo.insert!(answer, on_conflict: :nothing, conflict_target: [:session_id, :position])

      session = %{session | answers: Repo.all(answers_query(session.id))}
      if finished?(session), do: complete(session), else: session
    else
      session
    end
  end

  defp finished?(%{kind: "check"} = session),
    do: length(session.answers) >= check_length(session.subject, session.grade)

  defp finished?(session) do
    {slot, _missed} = practice_progress(session)
    slot >= length(session.plan)
  end

  defp answers_query(session_id),
    do: from(a in Answer, where: a.session_id == ^session_id, order_by: a.position)

  defp complete(session) do
    session |> Ecto.Changeset.change(completed_at: now()) |> Repo.update!()
  end

  @doc "Saves a finished practice game for a signed-in user."
  def save_game(%User{} = user, subject, grade, answers) do
    Repo.insert!(%Session{
      kind: "practice",
      subject: subject,
      grade: grade,
      user_id: user.id,
      completed_at: now(),
      answers: answers
    })
  end

  @doc """
  Gives a guest's check, and any practice after it, to `user`. Does nothing if
  they already have an owner.
  """
  def claim_session(id, %User{} = user) do
    Repo.update_all(
      from(s in Session, where: (s.id == ^id or s.check_id == ^id) and is_nil(s.user_id)),
      set: [user_id: user.id]
    )

    :ok
  end

  @doc "A user's finished sessions, newest first."
  def list_sessions(%User{} = user, kind) do
    Repo.all(
      from s in Session,
        where: s.user_id == ^user.id and s.kind == ^kind and not is_nil(s.completed_at),
        order_by: [desc: s.completed_at, desc: s.inserted_at],
        preload: :answers
    )
  end

  @doc """
  Results for each skill in a list of answers, in the order they were asked.

  A few answers are only a rough guide, so half right is "not sure yet".
  """
  def skill_results(answers) do
    for skill <- answers |> Enum.map(& &1.skill) |> Enum.uniq() do
      answers = Enum.filter(answers, &(&1.skill == skill))
      right = Enum.count(answers, & &1.correct)
      total = length(answers)

      %{
        skill: skill,
        right: right,
        total: total,
        status: status(right, total),
        mistake: repeated_mistake(answers)
      }
    end
  end

  defp status(_right, total) when total < 2, do: :unsure
  defp status(right, total) when right / total >= 0.75, do: :solid
  defp status(right, total) when right / total <= 0.25, do: :shaky
  defp status(_right, _total), do: :unsure

  # One slip may be chance, so only report a mistake made twice.
  defp repeated_mistake(answers) do
    answers
    |> Enum.map(& &1.mistake)
    |> Enum.reject(&is_nil/1)
    |> Enum.frequencies()
    |> Enum.filter(fn {_, times} -> times >= 2 end)
    |> Enum.max_by(&elem(&1, 1), fn -> {nil, 0} end)
    |> elem(0)
  end

  @doc """
  The Florida testing season a date belongs to, such as `"Winter 2026-27"`.

  Tests run in fall, winter and spring of a school year that starts in August.
  """
  def season(date) do
    {name, start} =
      case date.month do
        m when m in 8..11 -> {"Fall", date.year}
        12 -> {"Winter", date.year}
        m when m in 1..2 -> {"Winter", date.year - 1}
        _ -> {"Spring", date.year - 1}
      end

    next = (start + 1) |> rem(100) |> to_string() |> String.pad_leading(2, "0")
    "#{name} #{start}-#{next}"
  end

  defp delete_old_guest_sessions do
    cutoff = DateTime.add(now(), -@guest_days, :day)
    Repo.delete_all(from s in Session, where: is_nil(s.user_id) and s.inserted_at < ^cutoff)
  end

  defp now, do: DateTime.utc_now(:second)
end
