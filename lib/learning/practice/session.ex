defmodule Learning.Practice.Session do
  @moduledoc """
  One sitting: a `"check"` that finds weak skills, or a `"practice"` game.

  `user_id` is empty when nobody was signed in.
  """
  use Ecto.Schema

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "practice_sessions" do
    field :kind, :string
    field :subject, :string
    field :grade, :string
    field :completed_at, :utc_datetime

    belongs_to :user, Learning.Accounts.User
    has_many :answers, Learning.Practice.Answer, preload_order: [asc: :position]

    timestamps(type: :utc_datetime)
  end
end
