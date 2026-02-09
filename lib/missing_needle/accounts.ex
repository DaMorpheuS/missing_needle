defmodule MissingNeedle.Accounts do
  @moduledoc """
  The Accounts context.
  """

  import Ecto.Query, warn: false
  alias MissingNeedle.Repo

  alias MissingNeedle.Accounts.User

  ## User registration

  @doc """
  Registers a user.

  ## Examples

      iex> register_user(%{field: value})
      {:ok, %User{}}

      iex> register_user(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def register_user(attrs) do
    %User{}
    |> User.registration_changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking user changes.

  ## Examples

      iex> change_user_registration(user)
      %Ecto.Changeset{}

  """
  def change_user_registration(%User{} = user, attrs \\ %{}) do
    User.registration_changeset(user, attrs, hash_password: false, validate_email: false)
  end

  ## Authentication

  @doc """
  Gets a user by email and password.

  ## Examples

      iex> get_user_by_email_and_password("foo@example.com", "correct_password")
      {:ok, %User{}}

      iex> get_user_by_email_and_password("foo@example.com", "invalid_password")
      {:error, :unauthorized}

  """
  def get_user_by_email_and_password(email, password)
      when is_binary(email) and is_binary(password) do
    user = Repo.get_by(User, email: email)
    if User.valid_password?(user, password), do: {:ok, user}, else: {:error, :unauthorized}
  end

  def get_user_by_email_and_password(_, _), do: {:error, :unauthorized}

  @doc """
  Gets a single user.

  Raises `Ecto.NoResultsError` if the User does not exist.

  ## Examples

      iex> get_user!(123)
      %User{}

      iex> get_user!(456)
      ** (Ecto.NoResultsError)

  """
  def get_user!(id), do: Repo.get!(User, id)

  @doc """
  Updates a user.

  ## Examples

      iex> update_user(user, %{email: new_email})
      {:ok, %User{}}

      iex> update_user(user, %{email: bad_email})
      {:error, %Ecto.Changeset{}}

  """
  def update_user(%User{} = user, attrs) do
    # Only hash password if a new password is provided
    password_provided = attrs["password"] && String.trim(attrs["password"]) != ""
    
    changeset =
      user
      |> User.registration_changeset(attrs, hash_password: password_provided, validate_email: false)

    Repo.update(changeset)
  end

  @doc """
  Returns the list of users.
  """
  def list_users do
    Repo.all(User)
  end
end
