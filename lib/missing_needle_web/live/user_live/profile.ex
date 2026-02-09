defmodule MissingNeedleWeb.UserLive.Profile do
  use MissingNeedleWeb, :live_view

  alias MissingNeedle.Accounts
  alias MissingNeedle.Accounts.User

  @impl true
  def mount(_params, _session, socket) do
    user = socket.assigns.current_user
    changeset = Accounts.change_user_registration(user)

    {:ok,
     socket
     |> assign(:page_title, "Edit Profile")
     |> assign(:form, to_form(changeset))
     |> assign(:available_avatars, User.available_avatars())}
  end

  @impl true
  def handle_event("validate", %{"user" => user_params}, socket) do
    changeset =
      socket.assigns.current_user
      |> Accounts.change_user_registration(user_params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, form: to_form(changeset))}
  end

  @impl true
  def handle_event("update", %{"user" => user_params}, socket) do
    user = socket.assigns.current_user

    case Accounts.update_user(user, user_params) do
      {:ok, _updated_user} ->
        {:noreply,
         socket
         |> put_flash(:info, "Profile updated successfully")
         |> redirect(to: ~p"/items")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={@current_user}>
      <div class="max-w-2xl mx-auto">
        <h1 class="text-3xl font-bold mb-6">Edit Profile</h1>

        <div class="card bg-base-100 shadow-xl">
          <div class="card-body">
            <.form for={@form} id="profile-form" phx-change="validate" phx-submit="update">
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
                label="New Password (leave blank to keep current)"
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
                <.button type="submit">Update Profile</.button>
              </div>
            </.form>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end
end
