defmodule LearningWeb.CheckLive do
  @moduledoc """
  The math check. It gives no hints or right-or-wrong feedback until the end,
  and saves each answer so a child can pick up where they left off.
  """
  use LearningWeb, :live_view

  import LearningWeb.PictureComponents
  import LearningWeb.PracticeComponents

  alias Learning.{Practice, Speech}

  @grades ~w(kindergarten first second)
  @answer_colors ~w(answer-red answer-blue answer-green answer-purple)

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Math Check", grades: @grades, session: nil, question: nil)}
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

  def handle_event("start", %{"grade" => grade}, socket) when grade in @grades do
    session = Practice.start_check(grade, socket.assigns.current_user)
    {:noreply, push_patch(socket, to: ~p"/check/#{session.id}")}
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

  defp load(socket, %{completed_at: nil} = session),
    do: assign(socket, session: session, question: Practice.next_question(session))

  defp load(socket, session), do: push_navigate(socket, to: ~p"/check/#{session.id}/results")

  defp answer_color(index), do: Enum.at(@answer_colors, index)

  def render(assigns) do
    ~H"""
    <div class="main-container">
      <div :if={!@session} class="text-center">
        <div class="bounce-slow" style="font-size: 5rem; display: inline-block;">🐵</div>
        <h1 class="title title-red">Math Check</h1>
        <p class="subtitle" style="margin-bottom: 20px;">
          Find out what to practice!
        </p>
        <div class="info-box info-blue" style="text-align: left;">
          <strong>For grown-ups:</strong>
          Your child can tap 🔊 to hear a question. Help with reading if they need it, but let
          them choose. The questions get harder or easier as they go, so some will feel too hard.
          If they don't know, ask for their best guess, because the Star test needs an answer too.
          There are {Practice.check_length("first")} questions, as many as on the Star test.
        </div>
        <div style="display: flex; flex-direction: column; gap: 15px; max-width: 350px; margin: 0 auto;">
          <button
            :for={grade <- @grades}
            phx-click="start"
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
            Question {@question.position} of {Practice.check_length(@session.grade)}
          </span>
          <span class="grade-badge">{grade_label(@session.grade)}</span>
        </div>
        <div class="progress-container">
          <div
            class="progress-bar"
            style={"width: #{@question.position / Practice.check_length(@session.grade) * 100}%"}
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
          <.picture :if={@question[:picture]} picture={@question.picture} />
          <div class="question-row">
            <.read_aloud say={Speech.question(@question)} label="Read the question aloud" />
            <div class="question-text">{@question.question}</div>
          </div>
          <div class="answers">
            <button
              :for={{option, index} <- Enum.with_index(@question.options)}
              phx-click="answer"
              phx-value-answer={option}
              phx-value-position={@question.position}
              class={"answer-btn #{answer_color(index)}"}
            >
              {option}
            </button>
          </div>
        </div>
      </div>
    </div>
    """
  end
end
