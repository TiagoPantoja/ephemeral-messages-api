defmodule EphemeralApiWeb.SecretController do
  use EphemeralApiWeb, :controller

  alias EphemeralApi.Secrets

  @doc """
  Endpoint: POST /api/secrets
  Cria uma nova mensagem encriptada.
  """
  def create(conn, %{"message" => plaintext} = params) do
    ttl = Map.get(params, "ttl_seconds", 3600)

    case Secrets.create_secret(plaintext, ttl) do
      {:ok, secret} ->
        full_url = "#{EphemeralApiWeb.Endpoint.url()}/api/secrets/#{secret.id}"

        conn
        |> put_status(:created)
        |> json(%{
          message: "Segredo criado com sucesso e agendado para destruição.",
          id: secret.id,
          expires_at: secret.expires_at,
          link: full_url
        })

      {:error, _changeset} ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{error: "Falha ao processar o segredo. Verifique os dados enviados."})
    end
  end

  @doc """
  Endpoint: GET /api/secrets/:id
  Lê a mensagem encriptada e a destrói imediatamente do banco de dados.
  """
  def show(conn, %{"id" => id}) do
    case Secrets.read_secret(id) do
      {:ok, plaintext} ->
        conn
        |> put_status(:ok)
        |> json(%{
          status: "success",
          warning: "BURN AFTER READING: Esta mensagem foi permanentemente apagada do servidor.",
          data: plaintext
        })

      {:error, :not_found} ->
        conn
        |> put_status(:not_found)
        |> json(%{error: "Segredo não encontrado, expirado ou já consumido."})

      {:error, :decryption_failed} ->
        conn
        |> put_status(:internal_server_error)
        |> json(%{error: "Falha crítica ao descriptografar a mensagem."})
    end
  end
end
