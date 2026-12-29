defmodule Learning.Practice.Answer do
  @moduledoc """
  One answered question. `picked` is empty when the child didn't know, and
  `mistake` names the likely slip behind a wrong answer when there is one.
  """
  use Ecto.Schema

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "practice_answers" do
    field :position, :integer
    field :skill, :string
    field :level, :integer
    field :question, :string
    field :answer, :string
    field :picked, :string
    field :correct, :boolean
    field :hint_used, :boolean, default: false
    field :mistake, :string

    belongs_to :session, Learning.Practice.Session

    timestamps(type: :utc_datetime, updated_at: false)
  end

  @doc "Builds an answer from a question map. Reading questions have no level or mistakes."
  def new(question, position, picked, hint_used \\ false) do
    correct = picked == question.answer

    %__MODULE__{
      position: position,
      skill: question.type,
      level: question[:level],
      question: question.question,
      answer: question.answer,
      picked: picked,
      correct: correct,
      hint_used: hint_used,
      mistake: if(correct, do: nil, else: get_in(question, [:mistakes, picked]))
    }
  end
end
