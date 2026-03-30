defmodule EphemeralApi.Secrets do
  @moduledoc """
  Bounded Context para gestão de mensagens efêmeras.
  """
  alias EphemeralApi.Repo
  alias EphemeralApi.Secrets.Secret
  alias EphemeralApi.Security.Crypto
  alias EphemeralApi.Workers.DeleteSecret

  @doc """
  Cria um segredo encriptado e agenda a sua destruição.
  `ttl_seconds` define o tempo de vida (padrão: 1 hora = 3600 segundos).
  """
  def create_secret(plaintext, ttl_seconds \\ 3600) do
    id = Nanoid.generate()
    encrypted_content = Crypto.encrypt(plaintext)

    expires_at = DateTime.add(DateTime.utc_now(), ttl_seconds, :second)

    attrs = %{
      id: id,
      encrypted_content: encrypted_content,
      expires_at: expires_at
    }

    Ecto.Multi.new()
    |> Ecto.Multi.insert(:secret, Secret.changeset(%Secret{}, attrs))
    |> Ecto.Multi.insert(:job, DeleteSecret.new(%{"secret_id" => id}, scheduled_at: expires_at))
    |> Repo.transaction()
    |> case do
      {:ok, %{secret: secret}} -> {:ok, secret}
      {:error, _failed_operation, changeset, _changes_so_far} -> {:error, changeset}
    end
  end

  @doc """
  Lê um segredo, apagando-o imediatamente do banco (Burn after reading).
  """
  def read_secret(id) do
    case Repo.get(Secret, id) do
      nil ->
        {:error, :not_found}

      secret ->
        if DateTime.compare(secret.expires_at, DateTime.utc_now()) == :lt do
          Repo.delete!(secret)
          {:error, :not_found}
        else
          Repo.delete!(secret)

          case Crypto.decrypt(secret.encrypted_content) do
            {:ok, plaintext} -> {:ok, plaintext}
            {:error, _} -> {:error, :decryption_failed}
          end
        end
    end
  end
end
