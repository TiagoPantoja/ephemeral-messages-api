defmodule EphemeralApi.Repo do
  use Ecto.Repo,
    otp_app: :ephemeral_api,
    adapter: Ecto.Adapters.Postgres
end
