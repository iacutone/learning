defmodule LearningWeb.PracticeLive do
  @moduledoc """
  Ten questions on the skills a check found shaky.

  Unlike the check, it has hints. A miss is explained with a picture, then
  followed by a similar question.
  """
  use LearningWeb, :live_view

  import LearningWeb.AnswerComponents
  import LearningWeb.PictureComponents
  import LearningWeb.PracticeComponents

  alias Learning.{Practice, Speech}
  alias Learning.Questions

  def mount(%{"id" => id}, _session, socket) do
    case Practice.get_session(id, socket.assigns.current_user) do
      %{kind: "practice", check_id: check_id} = session when check_id != nil ->
        {:ok, socket |> assign(page_title: "Practice") |> load(session)}

      _ ->
        {:ok,
         socket
         |> put_flash(:error, "We couldn't find that practice. You may need to log in.")
         |> push_navigate(to: ~p"/check")}
    end
  end

  def handle_event("submit_picks", _params, %{assigns: %{question: %{} = question}} = socket) do
    case picked_answer(question, socket.assigns.picks) do
      nil ->
        {:noreply, socket}

      answer ->
        params = %{"position" => to_string(question.position), "answer" => answer}
        handle_event("answer", params, socket)
    end
  end

  def handle_event(event, params, socket) when event in ~w(toggle choose place),
    do: {:noreply, update(socket, :picks, &tap_pick(&1, event, params))}

  def handle_event("answer", %{"position" => position} = params, socket) do
    %{session: session, question: question, show_hint: hint_used} = socket.assigns

    if question && to_string(question.position) == position do
      session =
        Practice.answer_question(session, question.position, params["answer"], hint_used)

      # Shows what was saved, even if another tab answered first.
      answer = Enum.find(session.answers, &(&1.position == question.position))
      {:noreply, assign(socket, session: session, answer: answer)}
    else
      {:noreply, socket}
    end
  end

  def handle_event("hint", _params, socket), do: {:noreply, assign(socket, show_hint: true)}
  def handle_event("next", _params, socket), do: {:noreply, load(socket, socket.assigns.session)}

  def handle_event("practice_again", _params, socket) do
    case Practice.get_session(socket.assigns.session.check_id, socket.assigns.current_user) do
      nil ->
        {:noreply, push_navigate(socket, to: ~p"/check")}

      check ->
        {:noreply, push_navigate(socket, to: ~p"/practice/#{Practice.start_practice(check).id}")}
    end
  end

  defp load(socket, session) do
    question = Practice.next_question(session)

    socket
    |> assign(
      session: session,
      question: question,
      answer: nil,
      show_hint: false,
      picks: new_picks(question)
    )
    |> assign(results: if(question, do: [], else: Practice.skill_results(session.answers)))
  end

  defp answer_text(%{bins: _}), do: "Here's where each one goes."

  defp answer_text(%{read_options: _, answer: answer}),
    do: "The answer is: #{String.trim_trailing(answer, ".")}."

  defp answer_text(question), do: "It's #{String.trim_trailing(question.answer, ".")}."

  defp next_label(%{completed_at: nil}, %{correct: false}, %{retry: false}), do: "Try one like it"
  defp next_label(%{completed_at: nil}, _answer, _question), do: "Next question"
  defp next_label(_session, _answer, _question), do: "See how you did"

  def render(assigns) do
    ~H"""
    <div class="main-container">
      <div :if={@question}>
        <div class="header-bar">
          <span class="header-pill">
            Question {@question.slot} of {Practice.practice_length()}
          </span>
          <span class="grade-badge">{skill_label(@question.type)}</span>
        </div>
        <div class="progress-container">
          <div
            class="progress-bar"
            style={"width: #{@question.slot / Practice.practice_length() * 100}%"}
          >
            🐵
          </div>
        </div>

        <div class="card" id={"question-#{@question.position}"} phx-mounted={JS.focus()} tabindex="-1">
          <p :if={@question.retry} class="note text-center">Here's one like it. You can do this!</p>
          <.passages
            :if={@question[:passages]}
            passages={@question.passages}
            evidence={if @answer && !@answer.correct, do: @question[:evidence] || [], else: []}
          />
          <.clock
            :if={@question[:clock] && !(@answer && !@answer.correct)}
            hour={elem(@question.clock, 0)}
            minute={elem(@question.clock, 1)}
          />
          <.picture
            :if={@question[:picture] && !(@answer && !@answer.correct)}
            picture={@question.picture}
          />
          <div class="question-row">
            <.read_aloud
              :if={!@answer}
              say={Speech.question(@question)}
              label="Read the question aloud"
            />
            <.question_text text={@question.question} />
          </div>

          <.word_to_say :if={@question[:say_word] && !@answer} word={@question.say_word} />

          <div :if={!@answer}>
            <.answers question={@question} picks={@picks}>
              <button
                phx-click="answer"
                phx-value-position={@question.position}
                class="answer-btn answer-unknown"
              >
                🤔 I don't know yet
              </button>
            </.answers>
            <button :if={!@show_hint} phx-click="hint" class="hint-btn">💡 Milo's Hint</button>
            <div :if={@show_hint} class="hint-box question-row">
              <.read_aloud say={[Speech.say(@question.hint)]} label="Read the hint aloud" />
              <div>🐵 {@question.hint}</div>
            </div>
          </div>

          <div
            :if={@answer}
            role="status"
            class={"result-box #{if @answer.correct, do: "result-correct", else: "result-explain"}"}
          >
            <%= if @answer.correct do %>
              <div class="result-text">
                🐵 Yes! {if @question[:bins],
                  do: "They're all in the right place.",
                  else: answer_text(@question)}
              </div>
            <% else %>
              <div class="result-text">🐵 {answer_text(@question)}</div>
              <p :if={@answer.picked && !@question[:bins]} class="note">
                You picked {String.trim_trailing(@answer.picked, ".")}. Let's look:
              </p>
              <.picture picture={@question.explain.picture || @question[:picture]} />
              <.bins
                :if={@question[:bins]}
                bins={@question.bins}
                placed={Questions.right_bins(@question)}
              />
              <div class="question-row">
                <.read_aloud
                  say={Speech.explanation(@question)}
                  label="Read the explanation aloud"
                />
                <p class="explain-text">{@question.explain.text}</p>
              </div>
            <% end %>
            <button phx-click="next" class="btn btn-green">
              {next_label(@session, @answer, @question)}
            </button>
          </div>
        </div>
      </div>

      <div :if={!@question}>
        <div class="text-center" style="margin-bottom: 20px;">
          <div class="bounce-slow" style="font-size: 4rem; display: inline-block;">🐵</div>
          <h1 class="title title-green">Great practice!</h1>
        </div>
        <div class="card">
          <h2 class="section-title">What you practiced</h2>
          <div :for={result <- @results} class="skill-row">
            <div class="skill-name">{skill_label(result.skill)}</div>
            <strong>{result.right} of {result.total} right</strong>
          </div>
          <p class="note">
            Practicing again picks new questions, based on how these went.
          </p>
        </div>
        <div class="button-row">
          <button phx-click="practice_again" phx-disable-with="Starting..." class="btn btn-green">
            Practice again
          </button>
          <.link navigate={~p"/check/#{@session.check_id}/results"} class="btn btn-purple">
            Check results
          </.link>
        </div>
      </div>
    </div>
    """
  end
end
