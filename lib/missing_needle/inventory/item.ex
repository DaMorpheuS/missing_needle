defmodule MissingNeedle.Inventory.Item do
  use Ecto.Schema
  import Ecto.Changeset

  schema "items" do
    field :name, :string
    field :description, :string
    field :quantity, :integer, default: 1

    belongs_to :location, MissingNeedle.Inventory.Location

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(item, attrs) do
    item
    |> cast(attrs, [:name, :description, :quantity, :location_id])
    |> validate_required([:name, :location_id])
    |> validate_number(:quantity, greater_than: 0)
    |> foreign_key_constraint(:location_id)
  end
end
