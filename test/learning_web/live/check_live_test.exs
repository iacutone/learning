defmodule LearningWeb.CheckLiveTest do
  use LearningWeb.ConnCase

  import Phoenix.LiveViewTest
  import Learning.AccountsFixtures

  alias Learning.Practice

  defp start(conn, grade \\ "2nd Grade") do
    {:ok, view, _html} = live(conn, ~p"/check")
    view |> element("button", grade) |> render_click()
    "/check/" <> id = assert_patch(view)
    {view, id}
  end

  # A guest's finished check with nothing right
  defp finished_check(user \\ nil) do
    session = Practice.start_check("first", user)

    Enum.reduce(
      1..Practice.check_length("first"),
      session,
      &Practice.answer_question(&2, &1, nil)
    )
  end

  test "a guest can take the check and see results", %{conn: conn} do
    {view, id} = start(conn)

    for n <- 1..Practice.check_length("second") do
      assert render(view) =~ ~r/Question\s+#{n}\s+of/
      question = id |> Practice.get_session(nil) |> Practice.next_question()
      wrong = Enum.find(question.options, &(&1 != question.answer))
      view |> element(~s|button[phx-value-answer="#{wrong}"]|) |> render_click()
    end

    assert_redirect(view, ~p"/check/#{id}/results")
    {:ok, _view, html} = live(conn, ~p"/check/#{id}/results")

    assert html =~ "Practice first"
    assert html =~ "Place value"
    assert html =~ "Shaky"
    assert html =~ "Save these results"
  end

  test "gives no hints or right-or-wrong feedback", %{conn: conn} do
    {view, _id} = start(conn)
    html = view |> element("button.answer-red") |> render_click()

    assert html =~ ~r/Question\s+2\s+of/
    refute html =~ "hint"
    refute html =~ "result-"
  end

  test "needs an answer, as the Star test does", %{conn: conn} do
    {view, _id} = start(conn)
    refute render(view) =~ "know yet"
  end

  test "can read the question aloud", %{conn: conn} do
    {view, id} = start(conn)
    question = id |> Practice.get_session(nil) |> Practice.next_question()

    [say] =
      view
      |> render()
      |> LazyHTML.from_fragment()
      |> LazyHTML.query(".read-aloud")
      |> LazyHTML.attribute("data-say")

    assert Jason.decode!(say) == Learning.Speech.question(question)
  end

  test "picks up where it left off", %{conn: conn} do
    {view, id} = start(conn)
    view |> element("button.answer-red") |> render_click()

    {:ok, _view, html} = live(conn, ~p"/check/#{id}")
    assert html =~ ~r/Question\s+2\s+of/
  end

  test "shows a clock for time questions", %{conn: conn} do
    {view, _id} = start(conn, "1st Grade")
    for _ <- 1..7, do: view |> element("button.answer-red") |> render_click()
    assert has_element?(view, "svg.clock")
  end

  test "unfinished results go back to the check", %{conn: conn} do
    {_view, id} = start(conn)
    assert {:error, {:live_redirect, %{to: to}}} = live(conn, ~p"/check/#{id}/results")
    assert to == ~p"/check/#{id}"
  end

  test "someone else's results stay private", %{conn: conn} do
    session = finished_check(user_fixture())

    assert {:error, {:live_redirect, %{to: "/check"}}} =
             live(conn, ~p"/check/#{session.id}/results")

    assert redirected_to(post(conn, ~p"/check/#{session.id}/save")) == ~p"/check"
  end

  test "a parent can sign up to save results", %{conn: conn} do
    session = finished_check()
    conn = post(conn, ~p"/check/#{session.id}/save")
    assert redirected_to(conn) == ~p"/users/register"

    email = unique_user_email()

    {:ok, view, _html} = live(conn, ~p"/users/register")

    form =
      form(view, "#registration_form", user: %{email: email, password: valid_user_password()})

    render_submit(form)
    conn = follow_trigger_action(form, conn)
    assert redirected_to(conn) == ~p"/check/#{session.id}/results"

    user = Learning.Accounts.get_user_by_email(email)
    assert [%{id: id}] = Practice.list_sessions(user, "check")
    assert id == session.id

    {:ok, _view, html} = live(conn, ~p"/check/#{session.id}/results")
    refute html =~ "Save these results"
  end

  test "a signed-in parent can save an earlier guest check", %{conn: conn} do
    session = finished_check()
    user = user_fixture()
    conn = conn |> log_in_user(user) |> post(~p"/check/#{session.id}/save")

    assert redirected_to(conn) == ~p"/check/#{session.id}/results"
    assert [_] = Practice.list_sessions(user, "check")
  end
end
