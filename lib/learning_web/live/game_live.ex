defmodule LearningWeb.GameLive do
  use LearningWeb, :live_view

  import LearningWeb.PictureComponents
  import LearningWeb.PracticeComponents

  alias Learning.Practice
  alias Learning.Practice.Answer
  alias Learning.Questions.{Math, Reading, Words}

  @answer_colors ["answer-red", "answer-blue", "answer-green", "answer-purple"]

  @subjects ~w(math reading words)

  # The home page's subject cards link here with a subject already picked.
  def mount(params, _session, socket) do
    {:ok,
     assign(socket,
       grade: nil,
       subject: if(params["subject"] in @subjects, do: params["subject"]),
       game_started: false,
       questions: [],
       current_index: 0,
       score: 0,
       total_answered: 0,
       selected_answer: nil,
       show_result: false,
       game_over: false,
       show_hint: false,
       streak: 0,
       best_streak: 0,
       answers: [],
       result_saved: false
     )}
  end

  def handle_event("select_grade", %{"grade" => grade}, socket)
      when grade in ~w(kindergarten first second) do
    socket = assign(socket, grade: grade)
    if socket.assigns.subject, do: handle_event("start_game", %{}, socket), else: {:noreply, socket}
  end

  def handle_event("select_subject", %{"subject" => subject}, socket) when subject in @subjects do
    {:noreply, assign(socket, subject: subject)}
  end

  def handle_event("start_game", _params, socket) do
    questions = get_questions(socket.assigns.grade, socket.assigns.subject)

    {:noreply,
     assign(socket,
       game_started: true,
       questions: questions,
       current_index: 0,
       score: 0,
       total_answered: 0,
       selected_answer: nil,
       show_result: false,
       game_over: false,
       show_hint: false,
       streak: 0,
       best_streak: 0,
       answers: [],
       result_saved: false
     )}
  end


  # A second click on the same question
  def handle_event("select_answer", _params, %{assigns: %{show_result: true}} = socket),
    do: {:noreply, socket}

  def handle_event("select_answer", %{"answer" => answer}, socket) do
    %{current_index: index, show_hint: hint_used} = socket.assigns
    current_question = Enum.at(socket.assigns.questions, index)
    is_correct = answer == current_question.answer
    new_score = if is_correct, do: socket.assigns.score + 1, else: socket.assigns.score
    new_streak = if is_correct, do: socket.assigns.streak + 1, else: 0
    best_streak = max(new_streak, socket.assigns.best_streak)

    {:noreply,
     assign(socket,
       answers: socket.assigns.answers ++ [Answer.new(current_question, index + 1, answer, hint_used)],
       selected_answer: answer,
       show_result: true,
       score: new_score,
       total_answered: socket.assigns.total_answered + 1,
       streak: new_streak,
       best_streak: best_streak,
       show_hint: false
     )}
  end

  def handle_event("next_question", _params, socket) do
    next_index = socket.assigns.current_index + 1
    if next_index >= length(socket.assigns.questions) do
      socket = save_game_result(socket)
      {:noreply, assign(socket, game_over: true)}
    else
      {:noreply, assign(socket, current_index: next_index, selected_answer: nil, show_result: false, show_hint: false)}
    end
  end

  def handle_event("show_hint", _params, socket), do: {:noreply, assign(socket, show_hint: true)}

  def handle_event("restart_game", _params, socket) do
    {:noreply, assign(socket, grade: nil, subject: nil, game_started: false, questions: [], current_index: 0, score: 0, total_answered: 0, selected_answer: nil, show_result: false, game_over: false, show_hint: false, streak: 0, best_streak: 0, answers: [], result_saved: false)}
  end

  def handle_event("change_grade", _params, socket), do: {:noreply, assign(socket, grade: nil, subject: nil, game_started: false)}
  def handle_event("change_subject", _params, socket), do: {:noreply, assign(socket, subject: nil, game_started: false)}

  defp get_questions(grade, "reading"), do: grade |> reading() |> Enum.shuffle() |> Enum.take(10)

  defp get_questions(grade, "words") do
    for question <- grade |> words() |> Enum.shuffle() |> Enum.take(10) do
      question |> Map.put(:type, "vocabulary") |> Map.update!(:options, &Enum.shuffle/1)
    end
  end

  defp get_questions(grade, _), do: Math.practice_set(grade, 10)

  defp words("first"), do: Words.first_grade()
  defp words("second"), do: Words.second_grade()
  defp words(_), do: Words.kindergarten()

  defp reading("first"), do: Reading.first_grade()
  defp reading("second"), do: Reading.second_grade()
  defp reading(_), do: Reading.kindergarten()

  defp save_game_result(%{assigns: %{current_user: %{} = user, result_saved: false}} = socket) do
    %{subject: subject, grade: grade, answers: answers} = socket.assigns
    Practice.save_game(user, subject, grade, answers)
    assign(socket, result_saved: true)
  end

  defp save_game_result(socket), do: socket

  defp current_question(assigns), do: Enum.at(assigns.questions, assigns.current_index)
  defp subject_badge_class("math"), do: "badge badge-orange"
  defp subject_badge_class("reading"), do: "badge badge-blue"
  defp subject_badge_class(_), do: "badge badge-purple"

  defp get_encouragement(score, total) do
    pct = if total > 0, do: score / total * 100, else: 0
    cond do
      pct >= 90 -> {"🌟 SUPER STAR! 🌟", "You're amazing!"}
      pct >= 70 -> {"🎉 AWESOME JOB!", "Milo is so proud!"}
      pct >= 50 -> {"👍 GOOD TRY!", "Keep practicing!"}
      true -> {"💪 NICE EFFORT!", "You're learning!"}
    end
  end

  defp streak_message(streak) when streak >= 5, do: "🔥 #{streak} in a row! WOW!"
  defp streak_message(streak) when streak >= 3, do: "⭐ #{streak} in a row!"
  defp streak_message(_), do: nil
  defp milo_says(:correct), do: Enum.random(["YAY!", "AWESOME!", "YOU GOT IT!", "AMAZING!", "WOO HOO!"])
  defp milo_says(:incorrect), do: Enum.random(["Oops!", "Almost!", "Try again next time!", "Good try!"])

  defp answer_class(option, question, selected, show_result, idx) do
    base = Enum.at(@answer_colors, idx)
    cond do
      !show_result -> base
      option == question.answer -> "answer-correct"
      option == selected && option != question.answer -> "answer-wrong"
      true -> "answer-faded"
    end
  end


  def render(assigns) do
    ~H"""
    <div class="main-container">
      <%= if !@game_started do %>
        <%= if @grade == nil do %>
          <div class="text-center">
            <div class="bounce-slow" style="font-size: 5rem; display: inline-block;">🐵</div>
            <h1 class="title title-red">Pick Your Grade!</h1>
            <p :if={@subject} class="subtitle" style="margin-bottom: 10px;"><span class="grade-badge"><%= subject_label(@subject) %></span></p>
            <p class="subtitle" style="margin-bottom: 30px;">Milo will give you questions just right for you!</p>
            <div style="display: flex; flex-direction: column; gap: 15px; max-width: 350px; margin: 0 auto;">
              <button phx-click="select_grade" phx-value-grade="kindergarten" class="grade-btn grade-btn-unselected"><span style="font-size: 2rem;">🎒</span><span>Kindergarten</span></button>
              <button phx-click="select_grade" phx-value-grade="first" class="grade-btn grade-btn-unselected"><span style="font-size: 2rem;">📚</span><span>1st Grade</span></button>
              <button phx-click="select_grade" phx-value-grade="second" class="grade-btn grade-btn-unselected"><span style="font-size: 2rem;">🎓</span><span>2nd Grade</span></button>
            </div>
          </div>
        <% else %>
          <div class="text-center">
            <div class="bounce-slow" style="font-size: 5rem; display: inline-block;">🐵</div>
            <h1 class="title title-red">Pick a Subject!</h1>
            <p class="subtitle" style="margin-bottom: 10px;"><span class="grade-badge"><%= grade_label(@grade) %></span></p>
            <p class="subtitle" style="margin-bottom: 30px;">What do you want to practice?</p>
            <div style="display: flex; flex-direction: column; gap: 15px; max-width: 350px; margin: 0 auto;">
              <button phx-click="select_subject" phx-value-subject="math" class={"grade-btn #{if @subject == "math", do: "grade-btn-selected", else: "grade-btn-unselected"}"}><span style="font-size: 2rem;">🔢</span><span>Math</span></button>
              <button phx-click="select_subject" phx-value-subject="reading" class={"grade-btn #{if @subject == "reading", do: "grade-btn-selected", else: "grade-btn-unselected"}"}><span style="font-size: 2rem;">📖</span><span>Reading</span></button>
              <button phx-click="select_subject" phx-value-subject="words" class={"grade-btn #{if @subject == "words", do: "grade-btn-selected", else: "grade-btn-unselected"}"}><span style="font-size: 2rem;">📝</span><span>Words</span></button>
            </div>
            <%= if @subject do %>
              <div style="margin-top: 30px;"><button phx-click="start_game" class="btn btn-green">LET'S GO! 🚀</button></div>
            <% else %>
              <p style="margin-top: 30px; color: #888; font-weight: 600;">👆 Pick a subject to start!</p>
            <% end %>
            <div style="margin-top: 20px;"><button phx-click="change_grade" style="background: none; border: none; color: #888; font-weight: 600; cursor: pointer; text-decoration: underline;">← Change Grade</button></div>
          </div>
        <% end %>
      <% else %>
        <div class="quiz-header"><div class="quiz-header-pill"><span style="font-size: 2rem;">🐵</span><span class="quiz-header-text"><%= subject_label(@subject) %></span><span class="grade-badge"><%= grade_label(@grade) %></span></div></div>
        <%= if @game_over do %>
          <div class="card text-center">
            <div class="bounce-slow" style="font-size: 5rem; display: inline-block;">🐵</div>
            <% {title, subtitle} = get_encouragement(@score, @total_answered) %>
            <h2 class="title title-green"><%= title %></h2>
            <p class="subtitle"><%= subtitle %></p>
            <div class="score-box"><div class="score-number"><%= @score %> / <%= @total_answered %></div><div class="score-label">Stars Earned! ⭐</div></div>
            <%= if @best_streak > 0 do %><p style="font-size: 1.2rem; font-weight: 700; color: #FF9F43; margin-bottom: 20px;">🔥 Best streak: <%= @best_streak %> in a row!</p><% end %>
            <%= if @current_user && @result_saved do %>
              <div class="info-box info-green"><strong>✓ Score saved!</strong> <a href="/profile">See progress</a></div>
            <% else %><%= if !@current_user do %><div class="info-box info-blue"><strong><a href="/users/register" style="color: #FF6B6B;">Join the fun</a> to save scores! 🏆</strong></div><% end %><% end %>
            <div style="display: flex; gap: 15px; justify-content: center; flex-wrap: wrap;"><button phx-click="restart_game" class="btn btn-green">PLAY AGAIN! 🎮</button><button phx-click="change_subject" class="btn btn-orange" style="font-size: 1.2rem; padding: 14px 28px;">Change Subject</button></div>
          </div>
        <% else %>
          <div class="header-bar"><span class="header-pill">Question <%= @current_index + 1 %> of <%= length(@questions) %></span><span class="header-score">⭐ <%= @score %></span></div>
          <div class="progress-container"><div class="progress-bar" style={"width: #{(@current_index + 1) / length(@questions) * 100}%"}>🐵</div></div>
          <%= if streak_message(@streak) do %><div class="text-center"><span class="streak-banner"><%= streak_message(@streak) %></span></div><% end %>
          <div class="card">
            <% question = current_question(assigns) %>
            <span class={subject_badge_class(@subject)}><%= subject_label(@subject) %></span>
            <%= if Map.has_key?(question, :passage) do %><div class="passage-box"><%= question.passage %></div><% end %>
            <.clock :if={question[:clock]} hour={elem(question.clock, 0)} minute={elem(question.clock, 1)} />
            <.picture :if={question[:picture]} picture={question.picture} />
            <div class="question-text"><%= question.question %></div>
            <div><%= for {option, idx} <- Enum.with_index(question.options) do %><button phx-click="select_answer" phx-value-answer={option} disabled={@show_result} class={"answer-btn #{answer_class(option, question, @selected_answer, @show_result, idx)}"}><span><%= option %></span><%= if @show_result && option == question.answer do %><span style="font-size: 1.5rem;">✓</span><% end %><%= if @show_result && option == @selected_answer && option != question.answer do %><span style="font-size: 1.5rem;">✗</span><% end %></button><% end %></div>
            <%= if !@show_result && !@show_hint do %><button phx-click="show_hint" class="hint-btn">💡 Milo's Hint</button><% end %>
            <%= if @show_hint && !@show_result do %><div class="hint-box"><span style="font-size: 1.5rem;">🐵</span> <%= question.hint %></div><% end %>
            <%= if @show_result do %><div class={"result-box #{if @selected_answer == question.answer, do: "result-correct", else: "result-wrong"}"}><div style="font-size: 3.5rem;">🐵</div><%= if @selected_answer == question.answer do %><div class="result-text"><%= milo_says(:correct) %></div><% else %><div class="result-text"><%= milo_says(:incorrect) %></div><p style="font-weight: 700; margin-top: 8px;">The answer is: <u><%= question.answer %></u></p><% end %></div><% end %>
          </div>
          <%= if @show_result do %><div class="text-center" style="margin-top: 20px;"><button phx-click="next_question" class="btn btn-green"><%= if @current_index + 1 >= length(@questions), do: "SEE MY SCORE! 🏆", else: "NEXT! →" %></button></div><% end %>
        <% end %>
      <% end %>
    </div>
    """
  end
end
