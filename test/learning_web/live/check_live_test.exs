defmodule LearningWeb.CheckLiveTest do
  use LearningWeb.ConnCase

  import Phoenix.LiveViewTest
  import Learning.AccountsFixtures

  alias Learning.Practice
  alias Learning.Questions
  alias Learning.Questions.Math

  defp start(conn, grade \\ "2nd Grade") do
    {:ok, view, _html} = live(conn, ~p"/check")
    view |> element(~s|button[phx-value-subject="math"]|, grade) |> render_click()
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

  # Taps an answer, or taps each part of a pick-all answer and then Done
  defp answer(view, question, answer) do
    for option <- Questions.right_answers(%{question | answer: answer}) do
      view |> element(~s|button[phx-value-answer="#{option}"]|) |> render_click()
    end

    if question[:multiple], do: view |> element("button", "Done") |> render_click()
  end

  # A first grade check whose first question is a pick-all one
  defp pick_all_check do
    session = Practice.start_check("first", nil)
    question = Practice.next_question(session)
    if question[:multiple], do: {session, question}, else: pick_all_check()
  end

  test "a guest can take the check and see results", %{conn: conn} do
    {view, id} = start(conn)

    for n <- 1..Practice.check_length("second") do
      assert render(view) =~ ~r/Question\s+#{n}\s+of/
      question = id |> Practice.get_session(nil) |> Practice.next_question()
      wrong = Enum.find(Questions.possible_answers(question), &(&1 != question.answer))
      answer(view, question, wrong)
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

  test "pick-all questions need at least two picks and can be changed", %{conn: conn} do
    {session, question} = pick_all_check()
    {:ok, view, _html} = live(conn, ~p"/check/#{session.id}")
    [first, second | _] = Questions.right_answers(question)
    wrong = Enum.find(question.options, &(&1 not in Questions.right_answers(question)))
    tap = &(view |> element(~s|button[phx-value-answer="#{&1}"]|) |> render_click())

    tap.(first)
    assert has_element?(view, "button[disabled]", "Done")
    render_click(view, "submit_picks")
    assert Practice.get_session(session.id, nil).answers == []

    tap.(wrong)
    assert has_element?(view, ".answer-picked[aria-pressed=true]", wrong)
    tap.(wrong)
    refute has_element?(view, ".answer-picked", wrong)

    tap.(second)
    for option <- Questions.right_answers(question) -- [first, second], do: tap.(option)
    view |> element("button", "Done") |> render_click()

    assert [%{correct: true}] = Practice.get_session(session.id, nil).answers
    refute has_element?(view, ".answer-picked")
  end

  test "a guest can take the reading check", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/check")
    view |> element(~s|button[phx-value-subject="reading"]|, "1st Grade") |> render_click()
    "/check/" <> id = assert_patch(view)

    for n <- 1..27 do
      assert render(view) =~ ~r/Question\s+#{n}\s+of\s+27/
      question = id |> Practice.get_session(nil) |> Practice.next_question()

      if question[:bins] do
        for {detail, bin} <- Questions.right_bins(question) do
          assert has_element?(view, "button[disabled]", "Done")
          view |> element(~s|button[phx-value-answer="#{detail}"]|) |> render_click()
          view |> element(~s|button[phx-value-bin="#{bin}"]|) |> render_click()
        end

        view |> element("button", "Done") |> render_click()
      else
        render_click(view, "answer", %{"answer" => question.answer, "position" => "#{n}"})
      end
    end

    assert_redirect(view, ~p"/check/#{id}/results")
    {:ok, _view, html} = live(conn, ~p"/check/#{id}/results")
    assert html =~ "1st Grade reading"
    assert html =~ "Sounds in words"
    assert html =~ "Nothing stood out as shaky"
    refute html =~ "❌"
  end

  test "there's no reading check for other grades yet", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/check")

    assert render_click(view, "start", %{"subject" => "reading", "grade" => "second"}) =~
             "Skills Check"
  end

  test "pictures can be answers" do
    question =
      fn -> Math.generate("fractions", "first", 2) end
      |> Stream.repeatedly()
      |> Enum.find(& &1[:option_pictures])
      |> Map.put(:position, 1)

    html =
      render_component(&LearningWeb.AnswerComponents.answers/1,
        question: question,
        picks: [],
        inner_block: []
      )

    assert html
           |> LazyHTML.from_fragment()
           |> LazyHTML.query(".answer-picture svg")
           |> Enum.count() == 4

    assert html =~ ~s|aria-label="#{question.answer}"|
  end

  test "picks up where it left off", %{conn: conn} do
    {view, id} = start(conn)
    view |> element("button.answer-red") |> render_click()

    {:ok, _view, html} = live(conn, ~p"/check/#{id}")
    assert html =~ ~r/Question\s+2\s+of/
  end

  test "shows a clock for time questions", %{conn: conn} do
    {view, id} = start(conn, "1st Grade")

    for _ <- 1..7 do
      question = id |> Practice.get_session(nil) |> Practice.next_question()
      answer(view, question, question.answer)
    end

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
