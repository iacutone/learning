defmodule Learning.Repo.Migrations.ReplaceGameResultsWithPractice do
  use Ecto.Migration

  def up do
    drop table(:game_results)

    create table(:practice_sessions, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all)
      add :kind, :string, null: false
      add :subject, :string, null: false
      add :grade, :string, null: false
      add :completed_at, :utc_datetime
      timestamps(type: :utc_datetime)
    end

    create index(:practice_sessions, [:user_id])

    create table(:practice_answers, primary_key: false) do
      add :id, :binary_id, primary_key: true

      add :session_id,
          references(:practice_sessions, type: :binary_id, on_delete: :delete_all),
          null: false

      add :position, :integer, null: false
      add :skill, :string, null: false
      add :level, :integer
      add :question, :text, null: false
      add :answer, :string, null: false
      add :picked, :string
      add :correct, :boolean, null: false
      add :hint_used, :boolean, null: false, default: false
      add :mistake, :string
      timestamps(type: :utc_datetime, updated_at: false)
    end

    create unique_index(:practice_answers, [:session_id, :position])
  end

  # The old scores are gone, so this only restores the empty table.
  def down do
    drop table(:practice_answers)
    drop table(:practice_sessions)

    create table(:game_results, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :score, :integer, null: false
      add :total_questions, :integer, null: false
      add :best_streak, :integer, default: 0
      add :time_taken_seconds, :integer
      add :user_id, references(:users, on_delete: :delete_all, type: :binary_id), null: false
      timestamps(type: :utc_datetime)
    end

    create index(:game_results, [:user_id])
  end
end
