defmodule MissingNeedle.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  schema "users" do
    field :email, :string
    field :hashed_password, :string
    field :password, :string, virtual: true, redact: true
    field :role, :string, default: "user"
    field :first_name, :string
    field :last_name, :string
    field :avatar, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def registration_changeset(user, attrs, opts \\ []) do
    user
    |> cast(attrs, [:email, :password, :role, :first_name, :last_name, :avatar])
    |> validate_email(opts)
    |> validate_password(opts)
    |> validate_role()
  end

  @doc """
  Returns a list of available avatar options.
  """
  def available_avatars do
    [
      {"🐱", "cat"},
      {"🐶", "dog"},
      {"🐰", "rabbit"},
      {"🐻", "bear"},
      {"🐼", "panda"},
      {"🐨", "koala"},
      {"🦊", "fox"},
      {"🐯", "tiger"},
      {"🦁", "lion"},
      {"🐸", "frog"},
      {"🐷", "pig"},
      {"🐮", "cow"},
      {"🐴", "horse"},
      {"🦄", "unicorn"},
      {"🐙", "octopus"},
      {"🦉", "owl"},
      {"🐧", "penguin"},
      {"🦋", "butterfly"},
      {"🐝", "bee"},
      {"🌟", "star"},
      {"🎈", "balloon"},
      {"🎨", "palette"},
      {"🎭", "masks"},
      {"🎪", "circus"},
      {"🎯", "target"},
      {"🎲", "dice"},
      {"🎮", "game"},
      {"🎸", "guitar"},
      {"🎺", "trumpet"}
    ]
  end

  defp validate_role(changeset) do
    changeset
    |> validate_inclusion(:role, ["user", "admin"])
  end

  @doc """
  Returns true if the user is an admin.
  """
  def admin?(%__MODULE__{role: "admin"}), do: true
  def admin?(_), do: false

  defp validate_email(changeset, opts) do
    changeset
    |> validate_required([:email])
    |> validate_format(:email, ~r/^[^\s]+@[^\s]+$/, message: "must have the @ sign and no spaces")
    |> validate_length(:email, max: 160)
    |> unsafe_validate_unique(:email, MissingNeedle.Repo, opts)
    |> unique_constraint(:email)
  end

  defp validate_password(changeset, opts) do
    hash_password? = Keyword.get(opts, :hash_password, true)
    
    changeset =
      if hash_password? do
        changeset
        |> validate_required([:password])
        |> validate_length(:password, min: 4, max: 72)
      else
        # If not hashing password, only validate if password is present
        password = get_change(changeset, :password)
        if password && String.trim(password) != "" do
          changeset
          |> validate_length(:password, min: 4, max: 72)
        else
          changeset
        end
      end
    
    maybe_hash_password(changeset, opts)
  end

  defp maybe_hash_password(changeset, opts) do
    hash_password? = Keyword.get(opts, :hash_password, true)
    password = get_change(changeset, :password)

    if hash_password? && password && changeset.valid? do
      changeset
      |> put_change(:hashed_password, Argon2.hash_pwd_salt(password))
      |> delete_change(:password)
    else
      changeset
    end
  end

  @doc """
  Verifies the password.

  ## Examples

      iex> verify_password(user, "valid_password")
      true

      iex> verify_password(user, "invalid_password")
      false

  """
  def valid_password?(%__MODULE__{} = user, password)
      when is_binary(password) and byte_size(password) > 0 do
    Argon2.verify_pass(password, user.hashed_password)
  rescue
    _ -> false
  end

  def valid_password?(_, _) do
    Argon2.no_user_verify()
    false
  end

  @doc """
  Validates the current password otherwise adds an error to the changeset.
  """
  def validate_current_password(changeset, password) do
    if valid_password?(changeset.data, password) do
      changeset
    else
      add_error(changeset, :current_password, "is not valid")
    end
  end
end

