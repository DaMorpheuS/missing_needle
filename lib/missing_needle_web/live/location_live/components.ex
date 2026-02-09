defmodule MissingNeedleWeb.LocationLive.Components do
  use MissingNeedleWeb, :html

  attr :location, :map, required: true
  attr :editing_location, :integer, default: nil
  attr :depth, :integer, default: 0

  def location_tree(assigns) do
    ~H"""
    <div class="border-l-2 border-base-300 pl-4 ml-4">
      <div class="flex items-center justify-between py-2 group">
        <div class="flex items-center gap-2">
          <.icon name="hero-map-pin" class="w-5 h-5 text-primary" />
          <span class="font-semibold">{@location.name}</span>
          <span class="badge badge-ghost badge-sm">
            {if @location.items, do: length(@location.items), else: 0} items
          </span>
        </div>
        <div class="flex gap-2 opacity-0 group-hover:opacity-100 transition-opacity">
          <button
            phx-click="start_edit"
            phx-value-id={@location.id}
            class="btn btn-sm btn-ghost"
            title="Edit"
          >
            <.icon name="hero-pencil" class="w-4 h-4" />
          </button>
          <button
            phx-click="delete"
            phx-value-id={@location.id}
            data-confirm="Are you sure you want to delete this location and all its children?"
            class="btn btn-sm btn-ghost text-error"
            title="Delete"
          >
            <.icon name="hero-trash" class="w-4 h-4" />
          </button>
        </div>
      </div>
      <%= if children = get_children(@location) do %>
        <div class="mt-2 space-y-1">
          <%= for child <- children do %>
            <.location_tree location={child} editing_location={@editing_location} depth={@depth + 1} />
          <% end %>
        </div>
      <% end %>
    </div>
    """
  end

  defp get_children(location) do
    case Map.get(location, :children) do
      children when is_list(children) -> children
      %Ecto.Association.NotLoaded{} -> []
      _ -> []
    end
  end
end
