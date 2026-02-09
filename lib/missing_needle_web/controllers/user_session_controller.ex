defmodule MissingNeedleWeb.UserSessionController do
  use MissingNeedleWeb, :controller

  alias MissingNeedle.Accounts
  alias MissingNeedleWeb.UserAuth

  def create(conn, %{"_action" => "registered"}) do
    create(conn, conn.params, "Account created successfully!")
  end

  def create(conn, %{"_action" => "password_updated"}) do
    conn
    |> put_session(:user_return_to, ~p"/")
    |> create(conn.params, "Password updated successfully!")
  end

  def create(conn, params) do
    create(conn, params, "Welcome back!")
  end

  defp create(conn, %{"user" => user_params}, info) do
    %{"email" => email, "password" => password} = user_params

    case Accounts.get_user_by_email_and_password(email, password) do
      {:ok, user} ->
        conn
        |> put_flash(:info, info)
        |> UserAuth.log_in_user(user, user_params)

      {:error, _reason} ->
        # In production, do not disclose whether the email is registered.
        conn
        |> put_flash(:error, "Invalid email or password")
        |> put_flash(:email, String.slice(email, 0, 160))
        |> redirect(to: ~p"/login")
    end
  end

  def delete(conn, _params) do
    conn
    |> put_flash(:info, "Logged out successfully.")
    |> UserAuth.log_out_user()
  end
end
