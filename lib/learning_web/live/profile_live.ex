defmodule LearningWeb.ProfileLive do
  @moduledoc "Results over time for a signed-in parent."
  use LearningWeb, :live_view

  import LearningWeb.PracticeComponents

  alias Learning.Practice

  @recent_games 10

  def mount(_params, _session, socket) do
    user = socket.assigns.current_user
    games = Practice.list_sessions(user, "practice")

    {:ok,
     assign(socket,
       page_title: "My Progress",
       checks: user |> Practice.list_sessions("check") |> checks_by_grade(),
       games_played: length(games),
       recent_games: Enum.take(games, @recent_games)
     )}
  end

  # One table per grade, with the latest check from each season as a column.
  defp checks_by_grade(sessions) do
    for grade <- sessions |> Enum.map(& &1.grade) |> Enum.uniq() do
      seasons =
        sessions
        |> Enum.filter(&(&1.grade == grade))
        |> Enum.uniq_by(&Practice.season(&1.completed_at))
        |> Enum.reverse()
        |> Enum.map(fn session ->
          %{
            id: session.id,
            name: Practice.season(session.completed_at),
            results: Map.new(Practice.skill_results(session.answers), &{&1.skill, &1})
          }
        end)

      %{grade: grade, skills: Learning.Questions.Math.check_skills(grade), seasons: seasons}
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

      <div class="card">
        <h2 class="section-title">🧭 Math checks</h2>
        <%= if @checks == [] do %>
          <p class="note">No math checks yet. Take one before each Star test to compare them.</p>
        <% else %>
          <div :for={check <- @checks} class="season-scroll">
            <table class="season-table">
              <caption class="skill-name" style="text-align: left; padding-top: 12px;">
                {grade_label(check.grade)}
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
          </div>
          <p class="note">Each column is the latest check from that season.</p>
        <% end %>
        <a href="/check" class="btn btn-blue" style="font-size: 1.1rem; padding: 12px 24px;">
          Take a math check
        </a>
      </div>

      <div class="card">
        <h2 class="section-title">🎮 Practice games</h2>
        <%= if @recent_games == [] do %>
          <p class="note">No games played yet!</p>
        <% else %>
          <p class="note">Games played: {@games_played}</p>
          <div :for={game <- @recent_games} class="skill-row">
            <div>
              <div class="skill-name">{subject_label(game.subject)}</div>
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
