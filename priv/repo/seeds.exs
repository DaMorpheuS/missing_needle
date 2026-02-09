# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     MissingNeedle.Repo.insert!(%MissingNeedle.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

alias MissingNeedle.Accounts
alias MissingNeedle.Repo

# Create or update default admin user
email = "ruben.kaper@gmail.com"
password = "test"

case Repo.get_by(MissingNeedle.Accounts.User, email: email) do
  nil ->
    case Accounts.register_user(%{email: email, password: password, role: "admin"}) do
      {:ok, user} ->
        IO.puts("Created admin user: #{user.email}")

      {:error, changeset} ->
        IO.puts("Failed to create user:")
        IO.inspect(changeset.errors)
    end

  existing_user ->
    # Update password and ensure admin role
    changeset =
      existing_user
      |> Ecto.Changeset.change()
      |> MissingNeedle.Accounts.User.registration_changeset(%{password: password, role: "admin"})

    case Repo.update(changeset) do
      {:ok, _user} ->
        IO.puts("Updated admin user: #{email}")

      {:error, changeset} ->
        IO.puts("Failed to update user:")
        IO.inspect(changeset.errors)
    end
end
