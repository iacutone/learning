defmodule LearningWeb.ProfileLive do
  @moduledoc "Results over time for a signed-in parent."
  use LearningWeb, :live_view

  import LearningWeb.PracticeComponents

  alias Learning.Accounts
  alias Learning.Practice

  @recent_games 10

  def mount(_params, _session, socket) do
    user = socket.assigns.current_user
    games = Practice.list_sessions(user, "practice")

    {:ok,
     assign(socket,
       page_title: "My Progress",
       confirm_email: if(user.confirmed_at, do: nil, else: :ask),
       checks: user |> Practice.list_sessions("check") |> checks_by_subject(),
       games_played: length(games),
       recent_games: Enum.take(games, @recent_games)
     )}
  end

  def handle_event("send_confirmation", _params, socket) do
    sent =
      Accounts.deliver_user_confirmation_instructions(
        socket.assigns.current_user,
        &url(~p"/users/confirm/#{&1}")
      )

    status = if match?({:ok, _}, sent), do: :sent, else: :failed
    {:noreply, assign(socket, confirm_email: status)}
  end

  def handle_event("practice", %{"check" => id}, socket) do
    case Practice.get_session(id, socket.assigns.current_user) do
      %{kind: "check", completed_at: %DateTime{}} = check ->
        practice = Practice.start_practice(check)
        {:noreply, push_navigate(socket, to: ~p"/practice/#{practice.id}")}

      _ ->
        {:noreply, socket}
    end
  end

  # One table per subject and grade, with the latest check from each season as a column.
  defp checks_by_subject(sessions) do
    for {subject, grade} <- sessions |> Enum.map(&{&1.subject, &1.grade}) |> Enum.uniq() do
      seasons =
        sessions
        |> Enum.filter(&(&1.subject == subject and &1.grade == grade))
        |> Enum.uniq_by(&Practice.season(&1.completed_at))
        |> Enum.reverse()
        |> Enum.map(fn session ->
          %{
            id: session.id,
            name: Practice.season(session.completed_at),
            results: Map.new(Practice.skill_results(session.answers), &{&1.skill, &1})
          }
        end)

      %{
        name: "#{grade_label(grade)} #{subject}",
        skills: Learning.Questions.skills(subject, grade),
        seasons: seasons
      }
    end
  end

  defp score(session), do: Enum.count(session.answers, & &1.correct)
  defp format_date(datetime), do: Calendar.strftime(datetime, "%b %d, %Y")

  def render(assigns) do
    ~H"""
    <div class="main-container">
      <div class="text-center" style="margin-bottom: 30px;">
        <div class="bounce-slow" style="font-size: 4rem; display: inline-block;">🐵</div>
        <h1 class="title title-red">My Progress</h1>
      </div>

      <div :if={@confirm_email} id="confirm-email" class="info-box info-blue" role="status">
        <%= case @confirm_email do %>
          <% :ask -> %>
            <strong>Is {@current_user.email} right?</strong>
            <p>
              Please confirm it, so you can reset your password if you forget it.
              <a href="/users/settings">Change email</a>
            </p>
            <button
              phx-click="send_confirmation"
              phx-disable-with="Sending..."
              class="btn btn-blue"
              style="font-size: 1.1rem; padding: 12px 24px; margin-top: 12px;"
            >
              Send me a link
            </button>
          <% :sent -> %>
            <strong>Check your inbox.</strong> We sent a link to {@current_user.email}.
          <% :failed -> %>
            <strong>We couldn't send the email.</strong>
            Your results are safe. Please try again later.
        <% end %>
      </div>

      <div class="card">
        <h2 class="section-title">🧭 Skills checks</h2>
        <%= if @checks == [] do %>
          <p class="note">No checks yet. Take one before each Star test to compare them.</p>
        <% else %>
          <div :for={check <- @checks} class="season-scroll">
            <table class="season-table">
              <caption class="skill-name" style="text-align: left; padding-top: 12px;">
                {check.name}
              </caption>
              <thead>
                <tr>
                  <th scope="col">Skill</th>
                  <th :for={season <- check.seasons} scope="col">
                    <.link navigate={~p"/check/#{season.id}/results"}>{season.name}</.link>
                  </th>
                </tr>
              </thead>
              <tbody>
                <tr :for={skill <- check.skills}>
                  <th scope="row">{skill_label(skill)}</th>
                  <td :for={season <- check.seasons}>
                    <.status_pill
                      :if={season.results[skill]}
                      status={season.results[skill].status}
                    />
                  </td>
                </tr>
              </tbody>
            </table>
            <button
              phx-click="practice"
              phx-value-check={List.last(check.seasons).id}
              phx-disable-with="Starting..."
              class="btn btn-green"
              style="font-size: 1.1rem; padding: 12px 24px; margin: 12px 0;"
            >
              Practice {check.name}
            </button>
          </div>
          <p class="note">Each column is the latest check from that season.</p>
        <% end %>
        <a href="/check" class="btn btn-blue" style="font-size: 1.1rem; padding: 12px 24px;">
          Take a check
        </a>
      </div>

      <div class="card">
        <h2 class="section-title">🎮 Practice</h2>
        <%= if @recent_games == [] do %>
          <p class="note">No practice yet!</p>
        <% else %>
          <p class="note">Times practiced: {@games_played}</p>
          <div :for={game <- @recent_games} class="skill-row">
            <div>
              <div class="skill-name">
                {subject_label(game.subject)}{if game.check_id, do: " skills", else: " game"}
              </div>
              <div class="skill-detail">
                {grade_label(game.grade)} · {format_date(game.completed_at)}
              </div>
            </div>
            <strong>{score(game)}/{length(game.answers)}</strong>
          </div>
        <% end %>
      </div>

      <div class="button-row">
        <a href="/game" class="btn btn-green">Play Now! 🎮</a>
        <a href="/users/settings" class="btn btn-purple">⚙️ Settings</a>
      </div>
    </div>
    """
  end
end
