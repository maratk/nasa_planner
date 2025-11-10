defmodule NasaLive.Repo do
  use Ecto.Repo,
    otp_app: :nasa_live,
    adapter: Ecto.Adapters.Postgres
end
