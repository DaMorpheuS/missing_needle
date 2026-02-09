defmodule MissingNeedleWeb.AdminLive.Users do
  use MissingNeedleWeb, :live_view

  alias MissingNeedle.Accounts
  alias MissingNeedle.Accounts.User
  alias MissingNeedle.Repo

  @impl true
  def mount(_params, _session, socket) do
    if User.admin?(socket.assigns.current_user) do
      changeset = %User{} |> User.registration_changeset(%{}, hash_password: false, validate_email: false)
      
      {:ok,
       socket
       |> assign(:users, Accounts.list_users())
       |> assign(:form, to_form(changeset))
       |> assign(:editing_user, nil)
       |> assign(:show_add_form, false)
       |> assign(:page_title, "User Administration")
       |> assign(:available_avatars, User.available_avatars())}
    else
      {:ok,
       socket
       |> put_flash(:error, "You don't have permission to access this page")
       |> redirect(to: ~p"/")}
    end
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    user = Accounts.get_user!(id)
    
    # Prevent deleting yourself
    if user.id == socket.assigns.current_user.id do
      {:noreply,
       socket
       |> put_flash(:error, "You cannot delete your own account")}
    else
      Repo.delete(user)
      {:noreply,
       socket
       |> put_flash(:info, "User deleted successfully")
       |> assign(:users, Accounts.list_users())}
    end
  end

  @impl true
  def handle_event("validate", %{"user" => user_params}, socket) do
    changeset =
      %User{}
      |> User.registration_changeset(user_params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, form: to_form(changeset))}
  end

  @impl true
  def handle_event("save", %{"user" => user_params}, socket) do
    case Accounts.register_user(user_params) do
      {:ok, _user} ->
        changeset = %User{} |> User.registration_changeset(%{}, hash_password: false, validate_email: false)
        
        {:noreply,
         socket
         |> put_flash(:info, "User created successfully")
         |> assign(:users, Accounts.list_users())
         |> assign(:form, to_form(changeset))
         |> assign(:show_add_form, false)}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  @impl true
  def handle_event("toggle_add_form", _params, socket) do
    show_form = !socket.assigns.show_add_form
    
    socket =
      if show_form do
        changeset = %User{} |> User.registration_changeset(%{}, hash_password: false, validate_email: false)
        assign(socket, form: to_form(changeset))
      else
        socket
      end
    
    {:noreply, assign(socket, :show_add_form, show_form)}
  end

  @impl true
  def handle_event("cancel_add_form", _params, socket) do
    changeset = %User{} |> User.registration_changeset(%{}, hash_password: false, validate_email: false)
    
    {:noreply,
     socket
     |> assign(:show_add_form, false)
     |> assign(:form, to_form(changeset))}
  end

  @impl true
  def handle_event("start_edit", %{"id" => id}, socket) do
    user = Accounts.get_user!(id)
    changeset = Accounts.change_user_registration(user)

    {:noreply,
     socket
     |> assign(:editing_user, String.to_integer(id))
     |> assign(:form, to_form(changeset))}
  end

  @impl true
  def handle_event("cancel_edit", _params, socket) do
    changeset = %User{} |> User.registration_changeset(%{}, hash_password: false, validate_email: false)
    
    {:noreply,
     socket
     |> assign(:editing_user, nil)
     |> assign(:form, to_form(changeset))}
  end

  @impl true
  def handle_event("update", %{"user" => user_params, "id" => id}, socket) do
    user = Accounts.get_user!(id)

    case Accounts.update_user(user, user_params) do
      {:ok, _user} ->
        changeset = %User{} |> User.registration_changeset(%{}, hash_password: false, validate_email: false)
        
        {:noreply,
         socket
         |> put_flash(:info, "User updated successfully")
         |> assign(:users, Accounts.list_users())
         |> assign(:editing_user, nil)
         |> assign(:form, to_form(changeset))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={@current_user}>
      <div class="max-w-6xl mx-auto">
        <div class="flex items-center justify-between mb-6">
          <h1 class="text-3xl font-bold">User Administration</h1>
          <button
            phx-click="toggle_add_form"
            class="btn btn-primary btn-circle"
            title="Add New User"
          >
            <.icon name="hero-plus" class="w-6 h-6" />
          </button>
        </div>

        <%= if @show_add_form do %>
          <div class="card bg-base-100 shadow-xl mb-6">
            <div class="card-body">
              <div class="flex items-center justify-between mb-4">
                <h2 class="card-title">Add New User</h2>
                <button
                  phx-click="cancel_add_form"
                  class="btn btn-sm btn-ghost btn-circle"
                  title="Cancel"
                >
                  <.icon name="hero-x-mark" class="w-5 h-5" />
                </button>
              </div>
              <.form for={@form} id="user-form" phx-change="validate" phx-submit="save">
                <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                  <.input
                    field={@form[:first_name]}
                    type="text"
                    label="First Name"
                    placeholder="John"
                  />
                  <.input
                    field={@form[:last_name]}
                    type="text"
                    label="Last Name"
                    placeholder="Doe"
                  />
                </div>
                <.input
                  field={@form[:email]}
                  type="email"
                  label="Email"
                  required
                />
                <.input
                  field={@form[:password]}
                  type="password"
                  label="Password"
                  required
                />
                <.input
                  field={@form[:role]}
                  type="select"
                  label="Role"
                  options={[{"User", "user"}, {"Admin", "admin"}]}
                />
                
                <div class="form-control w-full mt-4">
                  <label class="label">
                    <span class="label-text">Avatar</span>
                  </label>
                  <div class="grid grid-cols-6 sm:grid-cols-10 gap-2 mt-2">
                    <%= for {emoji, key} <- @available_avatars do %>
                      <label class={[
                        "cursor-pointer p-2 rounded-lg border-2 transition-all hover:scale-110 text-2xl flex items-center justify-center",
                        if(Ecto.Changeset.get_field(@form.source, :avatar) == key, do: "border-primary bg-primary/10", else: "border-base-300 hover:border-primary/50")
                      ]}>
                        <input
                          type="radio"
                          name={@form[:avatar].name}
                          value={key}
                          checked={Ecto.Changeset.get_field(@form.source, :avatar) == key}
                          class="hidden"
                        />
                        {emoji}
                      </label>
                    <% end %>
                  </div>
                </div>
                
                <div class="card-actions justify-end mt-4">
                  <.button type="button" phx-click="cancel_add_form" class="btn-ghost">Cancel</.button>
                  <.button type="submit">Create User</.button>
                </div>
              </.form>
            </div>
          </div>
        <% end %>

        <div class="card bg-base-100 shadow-xl">
          <div class="card-body">
            <h2 class="card-title">All Users</h2>
            <div class="overflow-x-auto">
              <table class="table table-zebra">
                <thead>
                  <tr>
                    <th>Avatar</th>
                    <th>Name</th>
                    <th>Email</th>
                    <th>Role</th>
                    <th>Created</th>
                    <th>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  <%= for user <- @users do %>
                    <tr>
                      <td>
                        <%= if user.avatar do %>
                          <div class="w-8 h-8 rounded-full bg-base-200 flex items-center justify-center text-lg">
                            {avatar_emoji(user.avatar)}
                          </div>
                        <% else %>
                          <div class="w-8 h-8 rounded-full bg-primary text-primary-content flex items-center justify-center text-xs font-semibold leading-none">
                            {user_initials(user)}
                          </div>
                        <% end %>
                      </td>
                      <td class="font-semibold">
                        <%= if user.first_name || user.last_name do %>
                          {full_name(user)}
                        <% else %>
                          <span class="text-base-content/50">—</span>
                        <% end %>
                      </td>
                      <td>{user.email}</td>
                      <td>
                        <span class={[
                          "badge",
                          if(user.role == "admin", do: "badge-warning", else: "badge-info")
                        ]}>
                          {String.capitalize(user.role || "user")}
                        </span>
                      </td>
                      <td class="text-sm text-base-content/70">
                        {Calendar.strftime(user.inserted_at, "%Y-%m-%d")}
                      </td>
                      <td>
                        <div class="flex gap-2">
                          <button
                            phx-click="start_edit"
                            phx-value-id={user.id}
                            class="btn btn-sm btn-ghost"
                            title="Edit"
                          >
                            <.icon name="hero-pencil" class="w-4 h-4" />
                          </button>
                          <%= if user.id != @current_user.id do %>
                            <button
                              phx-click="delete"
                              phx-value-id={user.id}
                              data-confirm="Are you sure you want to delete this user?"
                              class="btn btn-sm btn-ghost text-error"
                              title="Delete"
                            >
                              <.icon name="hero-trash" class="w-4 h-4" />
                            </button>
                          <% end %>
                        </div>
                      </td>
                    </tr>
                  <% end %>
                </tbody>
              </table>
            </div>
          </div>
        </div>
      </div>
    </Layouts.app>

    <%= if @editing_user do %>
      <div class="fixed inset-0 bg-black/50 flex items-center justify-center z-50" phx-click="cancel_edit">
        <div class="card bg-base-100 shadow-2xl max-w-md w-full mx-4" phx-click-away="cancel_edit" onclick="event.stopPropagation()">
          <div class="card-body">
            <h2 class="card-title">Edit User</h2>
            <.form
              for={@form}
              id="edit-user-form"
              phx-change="validate"
              phx-submit="update"
              phx-value-id={@editing_user}
            >
              <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                <.input
                  field={@form[:first_name]}
                  type="text"
                  label="First Name"
                  placeholder="John"
                />
                <.input
                  field={@form[:last_name]}
                  type="text"
                  label="Last Name"
                  placeholder="Doe"
                />
              </div>
              <.input
                field={@form[:email]}
                type="email"
                label="Email"
              />
              <.input
                field={@form[:password]}
                type="password"
                label="New Password (leave blank to keep current)"
              />
              <.input
                field={@form[:role]}
                type="select"
                label="Role"
                options={[{"User", "user"}, {"Admin", "admin"}]}
              />
              
              <div class="form-control w-full mt-4">
                <label class="label">
                  <span class="label-text">Avatar</span>
                </label>
                <div class="grid grid-cols-6 sm:grid-cols-10 gap-2 mt-2">
                  <%= for {emoji, key} <- @available_avatars do %>
                    <label class={[
                      "cursor-pointer p-2 rounded-lg border-2 transition-all hover:scale-110 text-2xl flex items-center justify-center",
                      if(Ecto.Changeset.get_field(@form.source, :avatar) == key, do: "border-primary bg-primary/10", else: "border-base-300 hover:border-primary/50")
                    ]}>
                      <input
                        type="radio"
                        name={@form[:avatar].name}
                        value={key}
                        checked={Ecto.Changeset.get_field(@form.source, :avatar) == key}
                        class="hidden"
                      />
                      {emoji}
                    </label>
                  <% end %>
                </div>
              </div>
              
              <div class="flex justify-end gap-2 mt-4">
                <.button type="button" phx-click="cancel_edit" class="btn-ghost">Cancel</.button>
                <.button type="submit">Update User</.button>
              </div>
            </.form>
          </div>
        </div>
      </div>
    <% end %>
    """
  end

  defp user_initials(%User{first_name: first_name, last_name: last_name})
       when not is_nil(first_name) or not is_nil(last_name) do
    [first_name, last_name]
    |> Enum.filter(& &1)
    |> Enum.map(&String.first/1)
    |> Enum.join("")
    |> String.upcase()
  end

  defp user_initials(%User{email: email}) do
    email
    |> String.split("@")
    |> List.first()
    |> String.split(".")
    |> Enum.take(2)
    |> Enum.map(&String.first/1)
    |> Enum.join("")
    |> String.upcase()
  end

  defp full_name(%User{first_name: first_name, last_name: last_name}) do
    [first_name, last_name]
    |> Enum.filter(& &1)
    |> Enum.join(" ")
  end

  defp avatar_emoji(avatar_key) when is_binary(avatar_key) do
    User.available_avatars()
    |> Enum.find_value(fn {emoji, key} -> if key == avatar_key, do: emoji end)
    || "👤"
  end

  defp avatar_emoji(_), do: "👤"
end
