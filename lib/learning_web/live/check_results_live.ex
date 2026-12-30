defmodule LearningWeb.CheckResultsLive do
  @moduledoc "What a finished check found, written for parents."
  use LearningWeb, :live_view

  import LearningWeb.PracticeComponents

  alias Learning.Practice

  def mount(%{"id" => id}, _session, socket) do
    case Practice.get_session(id, socket.assigns.current_user) do
      %{kind: "check", completed_at: nil} = session ->
        {:ok, push_navigate(socket, to: ~p"/check/#{session.id}")}

      %{kind: "check"} = session ->
        results = Practice.skill_results(session.answers)

        {:ok,
         assign(socket,
           page_title: "Check Results",
           session: session,
           results: results,
           # The same three that practice starts with
           shaky:
             results
             |> Enum.filter(&(&1.status == :shaky))
             |> Enum.sort_by(&(&1.right / &1.total))
             |> Enum.take(3)
             |> Enum.map(&skill_label(&1.skill))
         )}

      _ ->
        {:ok,
         socket
         |> put_flash(:error, "We couldn't find those results. You may need to log in.")
         |> push_navigate(to: ~p"/check")}
    end
  end

  def handle_event("practice", _params, socket) do
    practice = Practice.start_practice(socket.assigns.session)
    {:noreply, push_navigate(socket, to: ~p"/practice/#{practice.id}")}
  end

  def render(assigns) do
    ~H"""
    <div class="main-container">
      <div class="text-center" style="margin-bottom: 20px;">
        <div style="font-size: 4rem;">🐵</div>
        <h1 class="title title-green">You did it!</h1>
        <p class="subtitle">
          {grade_label(@session.grade)} {@session.subject} · {Practice.season(@session.completed_at)}
        </p>
      </div>

      <div class="card">
        <h2 class="section-title">What we found</h2>
        <p class="note">
          <%= if @shaky == [] do %>
            Nothing stood out as shaky.
          <% else %>
            Practice first: <strong>{Enum.join(@shaky, ", ")}</strong>
          <% end %>
        </p>

        <div :for={result <- @results} class="skill-row">
          <div>
            <div class="skill-name">{skill_label(result.skill)}</div>
            <div class="skill-detail">
              {result.right} of {result.total} right<span :if={result.mistake}>, {mistake_label(
                result.mistake
              )}</span>
            </div>
          </div>
          <.status_pill status={result.status} />
        </div>

        <p class="note">
          This is a rough guide from a few questions on each skill, not a Star score. The questions adapt,
          so missing some is expected.
        </p>
      </div>

      <div :if={!@session.user_id} class="info-box info-blue no-print">
        <strong>Grown-ups: compare this with the next test.</strong>
        <p>Save it to a free account, or print it. Unsaved results are deleted after 30 days.</p>
        <.link
          href={~p"/check/#{@session.id}/save"}
          method="post"
          class="btn btn-blue"
          style="font-size: 1.1rem; padding: 12px 24px; margin-top: 12px;"
        >
          Save these results
        </.link>
      </div>

      <details class="card">
        <summary class="section-title">See every question</summary>
        <div :for={answer <- @session.answers} class="skill-row">
          <div>
            <div class="skill-name">{answer.question}</div>
            <div class="skill-detail">
              <%= if answer.correct do %>
                Answered {answer.picked}
              <% else %>
                Answered {answer.picked || "\"I don't know yet\""}. The answer is {answer.answer}.
              <% end %>
            </div>
          </div>
          <span aria-label={if answer.correct, do: "Right", else: "Wrong"}>
            {if answer.correct, do: "✅", else: "❌"}
          </span>
        </div>
      </details>

      <div class="button-row no-print">
        <button phx-click="practice" phx-disable-with="Starting..." class="btn btn-green">
          {if @shaky == [], do: "Practice", else: "Practice these skills"}
        </button>
        <button onclick="window.print()" class="btn btn-purple">Print</button>
      </div>
    </div>
    """
  end
end
