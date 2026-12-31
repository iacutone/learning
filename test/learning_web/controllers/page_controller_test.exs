defmodule LearningWeb.PageControllerTest do
  use LearningWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "Milo"
  end

  test "each subject card opens a game in that subject", %{conn: conn} do
    links =
      conn
      |> get(~p"/")
      |> html_response(200)
      |> LazyHTML.from_document()
      |> LazyHTML.query("a.subject-card")
      |> LazyHTML.attribute("href")

    assert links == ["/game?subject=reading", "/game?subject=math", "/game?subject=words"]
  end
end
