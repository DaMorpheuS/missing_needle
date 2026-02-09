defmodule MissingNeedleWeb.ItemLive.Index do
  use MissingNeedleWeb, :live_view

  alias MissingNeedle.Accounts.User
  alias MissingNeedle.Inventory
  alias MissingNeedle.Inventory.Item

  @impl true
  def mount(_params, _session, socket) do
    is_admin = User.admin?(socket.assigns.current_user)
    
    socket =
      socket
      |> assign(:items, list_items())
      |> assign(:search_query, "")
      |> assign(:editing_item, nil)
      |> assign(:is_admin, is_admin)
      |> assign(:form, to_form(%{}, as: :item))
      |> assign(:search_form, to_form(%{"query" => ""}, as: :search))
    
    socket =
      if is_admin do
        assign(socket, :locations, Inventory.list_locations_with_children())
      else
        socket
      end
    
    {:ok, socket}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Items")
    |> assign(:item, nil)
  end

  defp apply_action(socket, :new, _params) do
    socket
    |> assign(:page_title, "New Item")
    |> assign(:item, %Item{})
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    socket
    |> assign(:page_title, "Edit Item")
    |> assign(:item, Inventory.get_item!(id))
  end

  @impl true
  def handle_event("search", %{"search" => %{"query" => query}}, socket) do
    items =
      if String.trim(query) == "" do
        list_items()
      else
        Inventory.search_items(query)
      end

    {:noreply,
     socket
     |> assign(:items, items)
     |> assign(:search_query, query)
     |> assign(:search_form, to_form(%{"query" => query}, as: :search))}
  end

  @impl true
  def handle_event("clear_search", _params, socket) do
    {:noreply,
     socket
     |> assign(:items, list_items())
     |> assign(:search_query, "")
     |> assign(:search_form, to_form(%{"query" => ""}, as: :search))}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    if socket.assigns.is_admin do
      item = Inventory.get_item!(id)
      {:ok, _} = Inventory.delete_item(item)

      {:noreply,
       socket
       |> put_flash(:info, "Item deleted successfully")
       |> assign(:items, list_items())}
    else
      {:noreply,
       socket
       |> put_flash(:error, "You don't have permission to delete items")}
    end
  end

  @impl true
  def handle_event("validate", %{"item" => item_params}, socket) do
    if socket.assigns.is_admin do
      changeset =
        %Item{}
        |> Item.changeset(item_params)
        |> Map.put(:action, :validate)

      {:noreply, assign(socket, form: to_form(changeset))}
    else
      {:noreply,
       socket
       |> put_flash(:error, "You don't have permission to add items")}
    end
  end

  @impl true
  def handle_event("save", %{"item" => item_params}, socket) do
    if socket.assigns.is_admin do
      case Inventory.create_item(item_params) do
        {:ok, _item} ->
          {:noreply,
           socket
           |> put_flash(:info, "Item created successfully")
           |> assign(:items, list_items())
           |> assign(:form, to_form(%{}, as: :item))}

        {:error, %Ecto.Changeset{} = changeset} ->
          {:noreply, assign(socket, form: to_form(changeset))}
      end
    else
      {:noreply,
       socket
       |> put_flash(:error, "You don't have permission to add items")}
    end
  end

  @impl true
  def handle_event("update", %{"item" => item_params}, socket) do
    if socket.assigns.is_admin do
      id = socket.assigns.editing_item
      item = Inventory.get_item!(id)

      case Inventory.update_item(item, item_params) do
        {:ok, _item} ->
          {:noreply,
           socket
           |> put_flash(:info, "Item updated successfully")
           |> assign(:items, list_items())
           |> assign(:editing_item, nil)
           |> assign(:form, to_form(%{}, as: :item))}

        {:error, %Ecto.Changeset{} = changeset} ->
          {:noreply, assign(socket, form: to_form(changeset))}
      end
    else
      {:noreply,
       socket
       |> put_flash(:error, "You don't have permission to edit items")}
    end
  end

  @impl true
  def handle_event("start_edit", %{"id" => id}, socket) do
    if socket.assigns.is_admin do
      item = Inventory.get_item!(id)
      changeset = Inventory.change_item(item)

      {:noreply,
       socket
       |> assign(:editing_item, String.to_integer(id))
       |> assign(:form, to_form(changeset))}
    else
      {:noreply,
       socket
       |> put_flash(:error, "You don't have permission to edit items")}
    end
  end

  @impl true
  def handle_event("cancel_edit", _params, socket) do
    {:noreply,
     socket
     |> assign(:editing_item, nil)
     |> assign(:form, to_form(%{}, as: :item))}
  end

  defp list_items do
    Inventory.list_items()
  end

  defp location_options(locations) do
    # Build flat list of all locations with hierarchical names
    build_location_options(locations)
  end

  defp build_location_options(locations, prefix \\ "", acc \\ []) do
    Enum.reduce(locations, acc, fn location, acc ->
      name = if prefix == "", do: location.name, else: "#{prefix} > #{location.name}"
      acc = [{name, location.id} | acc]
      
      # Handle both loaded and not-loaded children associations
      children = 
        case location.children do
          %Ecto.Association.NotLoaded{} -> []
          children when is_list(children) -> children
          _ -> []
        end
      
      build_location_options(children, name, acc)
    end)
    |> Enum.reverse()
  end

  defp format_location_path(item) do
    if item.location do
      Inventory.build_location_path(item.location)
      |> Enum.join(" > ")
    else
      "No location"
    end
  end
end
