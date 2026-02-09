defmodule MissingNeedleWeb.UserMenu do
  use MissingNeedleWeb, :html

  alias MissingNeedle.Accounts.User

  attr :current_user, :any, required: true

  def user_menu(assigns) do
    ~H"""
    <div class="dropdown dropdown-end" phx-hook="Dropdown" id="user-menu">
      <div tabindex="0" role="button" class="btn btn-ghost btn-circle avatar">
        <%= if @current_user.avatar do %>
          <div class="w-10 h-10 rounded-full bg-base-200 flex items-center justify-center text-2xl">
            {avatar_emoji(@current_user.avatar)}
          </div>
        <% else %>
          <div class="w-10 h-10 rounded-full bg-primary text-primary-content flex items-center justify-center font-semibold text-sm leading-none">
            {user_initials(@current_user)}
          </div>
        <% end %>
      </div>
      <ul
        tabindex="0"
        class="dropdown-content menu bg-base-100 rounded-box z-[1] w-52 p-2 shadow-lg border border-base-300"
      >
        <li>
          <span class="text-sm font-semibold px-4 py-2">
            <%= if @current_user.first_name || @current_user.last_name do %>
              {full_name(@current_user)}
            <% else %>
              {@current_user.email}
            <% end %>
          </span>
        </li>
        <li class="divider my-0"></li>
        <li>
          <.link navigate={~p"/profile"} class="flex items-center gap-2">
            <.icon name="hero-user-circle" class="w-5 h-5" />
            Edit Profile
          </.link>
        </li>
        <%= if User.admin?(@current_user) do %>
          <li>
            <.link navigate={~p"/admin/users"} class="flex items-center gap-2">
              <.icon name="hero-users" class="w-5 h-5" />
              User Administration
            </.link>
          </li>
        <% end %>
        <li class="divider my-0"></li>
        <li>
          <.link href={~p"/logout"} method="delete" class="flex items-center gap-2 text-error">
            <.icon name="hero-arrow-right-on-rectangle" class="w-5 h-5" />
            Logout
          </.link>
        </li>
      </ul>
    </div>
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
