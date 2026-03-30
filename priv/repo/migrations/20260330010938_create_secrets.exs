defmodule EphemeralApi.Repo.Migrations.CreateSecrets do
  use Ecto.Migration

  def change do
    create table(:secrets, primary_key: false) do
      add :id, :string, primary_key: true, size: 21
      add :encrypted_content, :text, null: false

      add :expires_at, :utc_datetime, null: false

      timestamps()
    end
  end
end
