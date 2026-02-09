defmodule MissingNeedle.Inventory do
  @moduledoc """
  The Inventory context.
  """

  import Ecto.Query, warn: false
  alias MissingNeedle.Repo

  alias MissingNeedle.Inventory.{Location, Item}

  #
  # Location functions
  #

  @doc """
  Returns the list of locations.
  """
  def list_locations do
    Repo.all(Location)
  end

  @doc """
  Returns the list of root locations (locations without a parent).
  """
  def list_root_locations do
    Repo.all(from l in Location, where: is_nil(l.parent_id))
  end

  @doc """
  Returns the list of locations with their children preloaded recursively.
  """
  def list_locations_with_children do
    # Get all locations with items preloaded
    all_locations = Repo.all(
      from l in Location,
        preload: [:items]
    )
    
    # Build a map of parent_id -> children
    by_parent = Enum.group_by(all_locations, & &1.parent_id)
    
    # Recursively build the tree starting from root nodes (parent_id is nil)
    build_location_tree(by_parent, nil)
  end

  defp build_location_tree(by_parent, parent_id) do
    children = Map.get(by_parent, parent_id, [])
    
    Enum.map(children, fn location ->
      # Use struct update to properly set the children association
      struct(location, children: build_location_tree(by_parent, location.id))
    end)
  end

  @doc """
  Gets a single location.
  """
  def get_location!(id), do: Repo.get!(Location, id)

  @doc """
  Gets a location with its parent, children, and items preloaded.
  """
  def get_location_with_associations!(id) do
    Repo.get!(Location, id)
    |> Repo.preload([:parent, :children, :items])
  end

  @doc """
  Creates a location.
  """
  def create_location(attrs \\ %{}) do
    %Location{}
    |> Location.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a location.
  """
  def update_location(%Location{} = location, attrs) do
    location
    |> Location.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a location.
  """
  def delete_location(%Location{} = location) do
    Repo.delete(location)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking location changes.
  """
  def change_location(%Location{} = location, attrs \\ %{}) do
    Location.changeset(location, attrs)
  end

  @doc """
  Builds a hierarchical path for a location (e.g., "Room A > Cabinet B > Shelf 2")
  """
  def build_location_path(%Location{} = location) do
    build_path_recursive(location, [])
  end

  defp build_path_recursive(nil, acc), do: acc
  defp build_path_recursive(%Location{} = location, acc) do
    location = Repo.preload(location, :parent)
    new_acc = [location.name | acc]
    if location.parent do
      build_path_recursive(location.parent, new_acc)
    else
      new_acc
    end
  end

  #
  # Item functions
  #

  @doc """
  Returns the list of items.
  """
  def list_items do
    Repo.all(from i in Item, preload: :location)
  end

  @doc """
  Gets a single item.
  """
  def get_item!(id), do: Repo.get!(Item, id) |> Repo.preload(:location)

  @doc """
  Creates an item.
  """
  def create_item(attrs \\ %{}) do
    %Item{}
    |> Item.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates an item.
  """
  def update_item(%Item{} = item, attrs) do
    item
    |> Item.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes an item.
  """
  def delete_item(%Item{} = item) do
    Repo.delete(item)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking item changes.
  """
  def change_item(%Item{} = item, attrs \\ %{}) do
    Item.changeset(item, attrs)
  end

  @doc """
  Searches items by name or description.
  """
  def search_items(query_string) when is_binary(query_string) do
    search_term = "%#{query_string}%"

    Repo.all(
      from i in Item,
        where: ilike(i.name, ^search_term) or ilike(i.description, ^search_term),
        preload: :location
    )
  end

  @doc """
  Lists items for a specific location.
  """
  def list_items_by_location(location_id) do
    Repo.all(
      from i in Item,
        where: i.location_id == ^location_id,
        preload: :location
    )
  end
end
