defmodule MissingNeedleWeb.UserLoginLive do
  use MissingNeedleWeb, :live_view

  alias MissingNeedle.Accounts

  def mount(_params, _session, socket) do
    email = Phoenix.Flash.get(socket.assigns.flash, :email) || ""
    form = to_form(%{"email" => email}, as: "user")
    {:ok, assign(socket, form: form, trigger_submit: false)}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen flex items-center justify-center bg-gradient-to-br from-amber-50 via-yellow-50 to-orange-50 dark:from-gray-900 dark:via-gray-800 dark:to-gray-900">
      <div class="w-full max-w-md px-6">
        <div class="text-center mb-8">
          <div class="inline-block mb-6">
            <img src={~p"/images/haystack.png"} alt="Haystack with needle" class="w-48 h-48 md:w-64 md:h-64 mx-auto drop-shadow-2xl animate-pulse" />
          </div>
          <h1 class="text-4xl md:text-5xl font-bold text-gray-900 dark:text-white mb-2">
            Missing Needle
          </h1>
          <p class="text-lg text-gray-600 dark:text-gray-300">
            Find your stuff in the haystack
          </p>
        </div>

        <div class="bg-white dark:bg-gray-800 rounded-2xl shadow-xl p-8">
          <.form for={@form} id="login-form" action={~p"/login"} method="post" phx-change="validate" class="space-y-6">
            <.input
              field={@form[:email]}
              type="email"
              label="Email"
              placeholder="your@email.com"
              required
              autofocus
            />
            <.input
              field={@form[:password]}
              type="password"
              label="Password"
              placeholder="••••••••"
              required
            />
            <div class="flex items-center justify-between">
              <label class="flex items-center">
                <input type="checkbox" class="checkbox checkbox-sm" />
                <span class="ml-2 text-sm text-gray-600 dark:text-gray-300">Remember me</span>
              </label>
            </div>
            <.button type="submit" class="w-full">
              Log in
            </.button>
          </.form>
        </div>

        <div class="mt-6 text-center">
          <Layouts.theme_toggle />
        </div>
      </div>
    </div>
    """
  end

  def handle_event("validate", %{"user" => user_params}, socket) do
    %{"email" => email, "password" => password} = user_params

    form =
      %{"email" => email, "password" => password}
      |> to_form(as: "user")

    {:noreply, assign(socket, form: form)}
  end

  def handle_event("login", %{"user" => user_params}, socket) do
    %{"email" => email, "password" => password} = user_params

    case Accounts.get_user_by_email_and_password(email, password) do
      {:ok, _user} ->
        {:noreply,
         socket
         |> put_flash(:info, "Welcome back!")
         |> push_navigate(to: ~p"/")}

      {:error, _reason} ->
        # In production, do not disclose whether the email is registered.
        {:noreply,
         socket
         |> put_flash(:error, "Invalid email or password")
         |> assign(form: to_form(%{"email" => email}, as: "user"))}
    end
  end

end
