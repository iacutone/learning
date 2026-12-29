defmodule LearningWeb.PracticeLiveTest do
  use LearningWeb.ConnCase

  import Phoenix.LiveViewTest
  import Learning.AccountsFixtures

  alias Learning.{Practice, Speech}

  defp finished_check(user \\ nil) do
    session = Practice.start_check("first", user)

    Enum.reduce(
      1..Practice.check_length("first"),
      session,
      &Practice.answer_question(&2, &1, nil)
    )
  end

  defp current(practice), do: practice.id |> Practice.get_session(nil) |> Practice.next_question()

  defp pick(view, option),
    do: view |> element(~s|button[phx-value-answer="#{option}"]|) |> render_click()

  defp next(view), do: view |> element(~s|button[phx-click="next"]|) |> render_click()

  defp spoken(view) do
    view
    |> render()
    |> LazyHTML.from_fragment()
    |> LazyHTML.query(".read-aloud")
    |> LazyHTML.attribute("data-say")
    |> Enum.map(&Jason.decode!/1)
  end

  test "check results lead to practice", %{conn: conn} do
    check = finished_check()
    {:ok, view, _html} = live(conn, ~p"/check/#{check.id}/results")
    view |> element("button", "Practice these skills") |> render_click()

    assert_redirect(view, ~p"/practice/#{Practice.start_practice(check).id}")
  end

  test "My Progress leads to practice", %{conn: conn} do
    user = user_fixture()
    check = finished_check(user)
    {:ok, view, _html} = conn |> log_in_user(user) |> live(~p"/profile")
    view |> element("button", "Practice 1st Grade skills") |> render_click()

    assert_redirect(view, ~p"/practice/#{Practice.start_practice(check).id}")
  end

  test "a miss is explained, then followed by one like it", %{conn: conn} do
    practice = Practice.start_practice(finished_check())
    {:ok, view, _html} = live(conn, ~p"/practice/#{practice.id}")
    question = current(practice)

    html = view |> element("button.answer-unknown") |> render_click()
    assert html =~ "It&#39;s #{question.answer}."
    assert has_element?(view, ".explain-text")
    refute has_element?(view, ".answer-btn")

    assert next(view) =~ "one like it"
    assert render(view) =~ ~r/Question\s+1\s+of/

    question = current(practice)
    assert pick(view, question.answer) =~ "Yes!"
    assert next(view) =~ ~r/Question\s+2\s+of/
  end

  test "hints show on request and are recorded", %{conn: conn} do
    practice = Practice.start_practice(finished_check())
    {:ok, view, _html} = live(conn, ~p"/practice/#{practice.id}")
    refute has_element?(view, ".hint-box")

    view |> element("button", "Hint") |> render_click()
    assert has_element?(view, ".hint-box")

    pick(view, current(practice).answer)
    assert [%{hint_used: true}] = Practice.get_session(practice.id, nil).answers
  end

  test "can read the question, hint and explanation aloud", %{conn: conn} do
    practice = Practice.start_practice(finished_check())
    {:ok, view, _html} = live(conn, ~p"/practice/#{practice.id}")
    question = current(practice)
    assert spoken(view) == [Speech.question(question)]

    view |> element("button", "Hint") |> render_click()
    assert spoken(view) == [Speech.question(question), [Speech.say(question.hint)]]

    view |> element("button.answer-unknown") |> render_click()
    assert spoken(view) == [Speech.explanation(question)]
  end

  test "ends with results and another round", %{conn: conn} do
    practice = Practice.start_practice(finished_check())
    {:ok, view, _html} = live(conn, ~p"/practice/#{practice.id}")

    for _ <- 1..10 do
      pick(view, current(practice).answer)
      next(view)
    end

    assert render(view) =~ "What you practiced"
    view |> element("button", "Practice again") |> render_click()
    {path, _flash} = assert_redirect(view)
    refute path == ~p"/practice/#{practice.id}"
  end

  test "someone else's practice stays private", %{conn: conn} do
    practice = Practice.start_practice(finished_check(user_fixture()))
    assert {:error, {:live_redirect, %{to: "/check"}}} = live(conn, ~p"/practice/#{practice.id}")
  end

  test "a check isn't practice", %{conn: conn} do
    check = finished_check()
    assert {:error, {:live_redirect, %{to: "/check"}}} = live(conn, ~p"/practice/#{check.id}")
  end
end
