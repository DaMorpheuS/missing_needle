defmodule MissingNeedle.Repo do
  use Ecto.Repo,
    otp_app: :missing_needle,
    adapter: Ecto.Adapters.Postgres
end
