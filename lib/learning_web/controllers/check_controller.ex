defmodule LearningWeb.CheckController do
  use LearningWeb, :controller

  alias Learning.Practice

  @doc """
  Saves a guest's results to the current user's account. Without one, it
  remembers the results until the parent signs up or logs in.
  """
  def save(conn, %{"id" => id}) do
    user = conn.assigns.current_user

    case Practice.get_session(id, user) do
      nil ->
        conn
        |> put_flash(:error, "We couldn't find those results.")
        |> redirect(to: ~p"/check")

      session when is_nil(user) ->
        conn
        |> put_session(:claim_session_id, session.id)
        |> put_session(:user_return_to, ~p"/check/#{session.id}/results")
        |> redirect(to: ~p"/users/register")

      session ->
        Practice.claim_session(session.id, user)

        conn
        |> put_flash(:info, "Results saved!")
        |> redirect(to: ~p"/check/#{session.id}/results")
    end
  end
end
