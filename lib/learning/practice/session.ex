defmodule Learning.Practice.Session do
  @moduledoc """
  One sitting: a `"check"` that finds weak skills, or `"practice"`.

  Practice that follows a check has its `check_id` and a `plan`, the skill for
  each question in order. A practice game has neither.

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
    field :plan, {:array, :string}

    belongs_to :user, Learning.Accounts.User
    belongs_to :check, __MODULE__
    has_many :answers, Learning.Practice.Answer, preload_order: [asc: :position]

    timestamps(type: :utc_datetime)
  end
end
