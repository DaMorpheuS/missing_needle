defmodule MissingNeedleWeb.LocationLive.Index do
  use MissingNeedleWeb, :live_view

  alias MissingNeedle.Accounts.User
  alias MissingNeedle.Inventory
  alias MissingNeedle.Inventory.Location
  alias MissingNeedleWeb.LocationLive.Components

  @impl true
  def mount(_params, _session, socket) do
    if User.admin?(socket.assigns.current_user) do
      {:ok,
       socket
       |> assign(:locations, list_locations())
       |> assign(:form, to_form(%{}, as: :location))
       |> assign(:editing_location, nil)}
    else
      {:ok,
       socket
       |> put_flash(:error, "You don't have permission to access this page")
       |> redirect(to: ~p"/items")}
    end
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Locations")
    |> assign(:location, nil)
  end

  defp apply_action(socket, :new, _params) do
    socket
    |> assign(:page_title, "New Location")
    |> assign(:location, %Location{})
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    socket
    |> assign(:page_title, "Edit Location")
    |> assign(:location, Inventory.get_location!(id))
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    location = Inventory.get_location!(id)
    {:ok, _} = Inventory.delete_location(location)

    {:noreply,
     socket
     |> put_flash(:info, "Location deleted successfully")
     |> assign(:locations, list_locations())}
  end

  @impl true
  def handle_event("validate", %{"location" => location_params}, socket) do
    changeset =
      %Location{}
      |> Location.changeset(location_params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, form: to_form(changeset))}
  end

  @impl true
  def handle_event("save", %{"location" => location_params}, socket) do
    case Inventory.create_location(location_params) do
      {:ok, _location} ->
        {:noreply,
         socket
         |> put_flash(:info, "Location created successfully")
         |> assign(:locations, list_locations())
         |> assign(:form, to_form(%{}, as: :location))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  @impl true
  def handle_event("update", %{"location" => location_params, "id" => id}, socket) do
    location = Inventory.get_location!(id)

    case Inventory.update_location(location, location_params) do
      {:ok, _location} ->
        {:noreply,
         socket
         |> put_flash(:info, "Location updated successfully")
         |> assign(:locations, list_locations())
         |> assign(:editing_location, nil)
         |> assign(:form, to_form(%{}, as: :location))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  @impl true
  def handle_event("start_edit", %{"id" => id}, socket) do
    location = Inventory.get_location!(id)
    changeset = Inventory.change_location(location)

    {:noreply,
     socket
     |> assign(:editing_location, String.to_integer(id))
     |> assign(:form, to_form(changeset))}
  end

  @impl true
  def handle_event("cancel_edit", _params, socket) do
    {:noreply,
     socket
     |> assign(:editing_location, nil)
     |> assign(:form, to_form(%{}, as: :location))}
  end

  defp list_locations do
    # list_locations_with_children already returns the tree structure
    Inventory.list_locations_with_children()
  end

  defp location_options(locations, exclude_id \\ nil, prefix \\ "", acc \\ []) do
    Enum.reduce(locations, acc, fn location, acc ->
      if location.id != exclude_id do
        name = if prefix == "", do: location.name, else: "#{prefix} > #{location.name}"
        acc = [{name, location.id} | acc]
        # Recursively add children, but skip if this location is being excluded
        location_options(location.children || [], exclude_id, name, acc)
      else
        # Skip this location and all its children
        acc
      end
    end)
    |> Enum.reverse()
  end
end
