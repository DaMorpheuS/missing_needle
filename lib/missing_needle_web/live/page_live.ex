defmodule MissingNeedleWeb.PageLive do
  use MissingNeedleWeb, :live_view

  alias MissingNeedle.Accounts.User
  alias MissingNeedle.Inventory

  @impl true
  def mount(_params, _session, socket) do
    socket =
      socket
      |> assign(:items, list_items())
      |> assign(:search_query, "")
      |> assign(:search_form, to_form(%{"query" => ""}, as: :search))

    {:ok, socket}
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
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={@current_user}>
      <div class="max-w-4xl mx-auto space-y-6">
        <div class="text-center mb-8">
          <h1 class="text-5xl font-bold mb-4">Welcome to Missing Needle</h1>
          <p class="text-xl text-base-content/70">
            Find your stuff in the haystack
          </p>
        </div>

        <div class="card bg-base-100 shadow-xl">
          <div class="card-body">
            <h2 class="text-lg font-semibold mb-4">Search Items</h2>
            <.form for={@search_form} id="search-form" phx-submit="search">
              <div class="flex gap-2 items-center">
                <div class="flex-1">
                  <.input
                    field={@search_form[:query]}
                    type="text"
                    placeholder="Search by name or description..."
                    label=""
                  />
                </div>
                <button type="submit" class="btn btn-primary whitespace-nowrap">
                  <.icon name="hero-magnifying-glass" class="w-5 h-5" />
                  Search
                </button>
                <%= if @search_query != "" do %>
                  <button
                    type="button"
                    phx-click="clear_search"
                    class="btn btn-ghost whitespace-nowrap"
                  >
                    Clear
                  </button>
                <% end %>
              </div>
            </.form>
          </div>
        </div>

        <div class="card bg-base-100 shadow-xl">
          <div class="card-body">
            <h2 class="card-title mb-4">All Items</h2>
            <%= if @items == [] do %>
              <div class="text-center py-8 text-base-content/60">
                <%= if @search_query == "" do %>
                  No items found.
                <% else %>
                  No items match your search.
                <% end %>
              </div>
            <% else %>
              <div class="overflow-x-auto">
                <table class="table table-zebra">
                  <thead>
                    <tr>
                      <th>Name</th>
                      <th>Description</th>
                      <th>Quantity</th>
                      <th>Location</th>
                    </tr>
                  </thead>
                  <tbody>
                    <%= for item <- @items do %>
                      <tr>
                        <td class="font-semibold">{item.name}</td>
                        <td>
                          <%= if item.description do %>
                            <span class="text-sm text-base-content/70">{item.description}</span>
                          <% else %>
                            <span class="text-base-content/40">—</span>
                          <% end %>
                        </td>
                        <td>
                          <span class="badge badge-primary">{item.quantity}</span>
                        </td>
                        <td>
                          <span class="text-sm">{format_location_path(item)}</span>
                        </td>
                      </tr>
                    <% end %>
                  </tbody>
                </table>
              </div>
            <% end %>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end

  defp list_items do
    Inventory.list_items()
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
