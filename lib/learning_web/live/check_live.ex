defmodule LearningWeb.CheckLive do
  @moduledoc """
  The math and reading checks. They give no hints or right-or-wrong feedback until the end,
  and save each answer so a child can pick up where they left off.
  """
  use LearningWeb, :live_view

  import LearningWeb.AnswerComponents
  import LearningWeb.PictureComponents
  import LearningWeb.PracticeComponents

  alias Learning.{Practice, Speech}
  alias Learning.Questions

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Skills Check", session: nil, question: nil)}
  end

  def handle_params(%{"id" => id}, _uri, socket) do
    case Practice.get_session(id, socket.assigns.current_user) do
      %{kind: "check"} = session ->
        {:noreply, load(socket, session)}

      _ ->
        {:noreply,
         socket
         |> put_flash(:error, "We couldn't find that check. You may need to log in.")
         |> push_navigate(to: ~p"/check")}
    end
  end

  def handle_params(_params, _uri, socket),
    do: {:noreply, assign(socket, session: nil, question: nil)}

  def handle_event("start", %{"subject" => subject, "grade" => grade}, socket)
      when subject in ~w(math reading) do
    if grade in Questions.grades(subject) do
      session = Practice.start_check(subject, grade, socket.assigns.current_user)
      {:noreply, push_patch(socket, to: ~p"/check/#{session.id}")}
    else
      {:noreply, socket}
    end
  end

  def handle_event("answer", %{"position" => position} = params, socket) do
    session =
      Practice.answer_question(
        socket.assigns.session,
        String.to_integer(position),
        params["answer"]
      )

    {:noreply, load(socket, session)}
  end

  def handle_event("submit_picks", _params, socket) do
    %{session: session, question: question, picks: picks} = socket.assigns

    case picked_answer(question, picks) do
      nil ->
        {:noreply, socket}

      answer ->
        {:noreply, load(socket, Practice.answer_question(session, question.position, answer))}
    end
  end

  def handle_event(event, params, socket) when event in ~w(toggle choose place),
    do: {:noreply, update(socket, :picks, &tap_pick(&1, event, params))}

  defp load(socket, %{completed_at: nil} = session),
    do: assign_question(assign(socket, session: session), Practice.next_question(session))

  defp load(socket, session), do: push_navigate(socket, to: ~p"/check/#{session.id}/results")

  defp assign_question(socket, question),
    do: assign(socket, question: question, picks: new_picks(question))

  def render(assigns) do
    ~H"""
    <div class="main-container">
      <div :if={!@session} class="text-center">
        <div class="bounce-slow" style="font-size: 5rem; display: inline-block;">🐵</div>
        <h1 class="title title-red">Skills Check</h1>
        <p class="subtitle" style="margin-bottom: 20px;">
          Find out what to practice!
        </p>
        <div class="info-box info-blue" style="text-align: left;">
          <strong>For grown-ups:</strong>
          Your child can tap 🔊 to hear a question. In the math check, help with reading if they
          need it. In the reading check, turn the sound up. Let them read the words in the box on
          their own, unless the page says to listen. The questions get harder or easier as they
          go, so some will feel too hard. If they don't
          know, ask for their best guess, because the Star test needs an answer too. The math
          check has {Practice.check_length("math", "first")} questions and the reading check has {Practice.check_length(
            "reading",
            "first"
          )}, as many as on Star.
        </div>
        <div :for={subject <- ~w(math reading)} class="check-subject">
          <h2 class="section-title">{subject_label(subject)}</h2>
          <button
            :for={grade <- Questions.grades(subject)}
            phx-click="start"
            phx-value-subject={subject}
            phx-value-grade={grade}
            phx-disable-with="Starting..."
            class="grade-btn grade-btn-unselected"
          >
            {grade_label(grade)}
          </button>
        </div>
      </div>

      <div :if={@question}>
        <div class="header-bar">
          <span class="header-pill">
            Question {@question.position} of {Practice.check_length(@session.subject, @session.grade)}
          </span>
          <span class="grade-badge">{grade_label(@session.grade)}</span>
        </div>
        <div class="progress-container">
          <div
            class="progress-bar"
            style={"width: #{@question.position / Practice.check_length(@session.subject, @session.grade) * 100}%"}
          >
            🐵
          </div>
        </div>
        <div class="card" id={"question-#{@question.position}"}>
          <.clock
            :if={@question[:clock]}
            hour={elem(@question.clock, 0)}
            minute={elem(@question.clock, 1)}
          />
          <.passages :if={@question[:passages]} passages={@question.passages} />
          <.picture :if={@question[:picture]} picture={@question.picture} />
          <div class="question-row">
            <.read_aloud say={Speech.question(@question)} label="Read the question aloud" />
            <.question_text text={@question.question} />
          </div>
          <.listen_note question={@question} />
          <.answers question={@question} picks={@picks} />
        </div>
      </div>
    </div>
    """
  end
end
