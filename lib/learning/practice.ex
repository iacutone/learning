defmodule Learning.Practice do
  @moduledoc """
  Saves what children answer and works out which skills need practice.

  The math check asks four questions on each of five skills. Each skill starts at
  level 2 and moves up after a right answer and down after a wrong one.
  """

  import Ecto.Query, warn: false

  alias Learning.Accounts.User
  alias Learning.Practice.{Answer, Session}
  alias Learning.Questions.Math
  alias Learning.Repo

  @check_length 20
  @guest_days 30

  def check_length, do: @check_length

  @doc "Starts a math check. `user` is nil when nobody is signed in."
  def start_check(grade, user) do
    delete_old_guest_sessions()

    session =
      Repo.insert!(%Session{
        kind: "check",
        subject: "math",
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
  The next question in a check, or nil when it's finished.

  The same session and position always give the same question, so a child can
  refresh or reconnect without losing their place.
  """
  def next_question(%Session{completed_at: nil, kind: "check"} = session) do
    position = length(session.answers) + 1
    skills = Math.check_skills(session.grade)
    skill = Enum.at(skills, rem(position - 1, length(skills)))

    :rand.seed(:exsss, :erlang.phash2({session.id, position}))

    question =
      Math.new_question(
        skill,
        session.grade,
        next_level(session.answers, skill),
        Enum.map(session.answers, &Math.key/1)
      )

    Map.put(question, :position, position)
  end

  def next_question(%Session{}), do: nil

  defp next_level(answers, skill) do
    case answers |> Enum.filter(&(&1.skill == skill)) |> List.last() do
      nil -> 2
      %{correct: true, level: level} -> min(level + 1, 3)
      %{level: level} -> max(level - 1, 1)
    end
  end

  @doc """
  Saves the answer to the question at `position` and returns the updated session.

  Repeated clicks, stale tabs and options that weren't offered change nothing.
  """
  def answer_check(%Session{} = session, position, picked) do
    session = Repo.preload(session, :answers, force: true)
    question = next_question(session)

    if question && question.position == position && picked in [nil | question.options] do
      answer = %{Answer.new(question, position, picked) | session_id: session.id}

      # A second tab may have just saved the same position.
      Repo.insert!(answer, on_conflict: :nothing, conflict_target: [:session_id, :position])

      if position == @check_length, do: complete(session)
      %{Repo.get!(Session, session.id) | answers: Repo.all(answers_query(session.id))}
    else
      session
    end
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

  @doc "Gives a guest's session to `user`. Does nothing if it already has an owner."
  def claim_session(id, %User{} = user) do
    Repo.update_all(from(s in Session, where: s.id == ^id and is_nil(s.user_id)),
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

  Four answers are only a rough guide, so two out of four is "not sure yet".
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

  defp status(_right, total) when total < 4, do: :unsure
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
