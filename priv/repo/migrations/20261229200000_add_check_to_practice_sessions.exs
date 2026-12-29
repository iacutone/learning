defmodule Learning.Repo.Migrations.AddCheckToPracticeSessions do
  use Ecto.Migration

  def change do
    alter table(:practice_sessions) do
      add :check_id, references(:practice_sessions, type: :binary_id, on_delete: :delete_all)
      add :plan, {:array, :string}
    end

    create index(:practice_sessions, [:check_id])
  end
end
