defmodule LearningWeb.ProfileLiveTest do
  use LearningWeb.ConnCase

  import Phoenix.LiveViewTest

  alias Learning.Practice
  alias Learning.Practice.{Answer, Session}
  alias Learning.Repo

  test "redirects if not logged in", %{conn: conn} do
    assert redirected_to(get(conn, ~p"/profile")) == ~p"/users/log_in"
  end

  describe "signed in" do
    setup :register_and_log_in_user

    test "shows an empty state", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/profile")
      assert html =~ "No math checks yet"
      assert html =~ "No games played yet"
    end

    test "compares the latest check from each season", %{conn: conn, user: user} do
      winter = check(user, ~U[2026-12-29 12:00:00Z], nil)
      check(user, ~U[2027-05-01 12:00:00Z], nil)
      spring = check(user, ~U[2027-05-08 12:00:00Z], :right)

      {:ok, view, html} = live(conn, ~p"/profile")

      assert html =~ ~r/Winter 2026-27.*Spring 2026-27/s
      assert has_element?(view, ~s|a[href="/check/#{winter.id}/results"]|)
      assert has_element?(view, ~s|a[href="/check/#{spring.id}/results"]|)
      assert view |> render() |> then(&Regex.scan(~r/scope="col"/, &1)) |> length() == 3
      assert html =~ "Shaky"
      assert html =~ "Solid"
    end

    test "shows practice games", %{conn: conn, user: user} do
      answers = for n <- 1..10, do: answer(n, n <= 8)
      Practice.save_game(user, "math", "first", answers)

      {:ok, _view, html} = live(conn, ~p"/profile")
      assert html =~ "8/10"
      assert html =~ "Games played: 1"
    end
  end

  defp check(user, completed_at, picks) do
    session = Practice.start_check("first", user)

    Enum.reduce(1..20, session, fn n, session ->
      pick = if picks == :right, do: Practice.next_question(session).answer
      Practice.answer_check(session, n, pick)
    end)

    Session
    |> Repo.get!(session.id)
    |> Ecto.Changeset.change(completed_at: completed_at)
    |> Repo.update!()
  end

  defp answer(position, correct) do
    %Answer{
      position: position,
      skill: "addition",
      question: "1 + 1",
      answer: "2",
      correct: correct
    }
  end
end
