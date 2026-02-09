defmodule MissingNeedle.Repo.Migrations.CreateItems do
  use Ecto.Migration

  def change do
    create table(:items) do
      add :name, :string, null: false
      add :description, :text
      add :quantity, :integer, default: 1
      add :location_id, references(:locations, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:items, [:location_id])
    create index(:items, [:name])
  end
end
