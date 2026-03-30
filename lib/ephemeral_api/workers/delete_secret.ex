defmodule EphemeralApi.Workers.DeleteSecret do
  @moduledoc """
  Worker responsável por deletar segredos expirados.
  Garante que nenhuma mensagem sobreviva após o seu TTL.
  """
  use Oban.Worker, queue: :default

  alias EphemeralApi.Repo
  alias EphemeralApi.Secrets.Secret
  require Logger

  @impl Oban.Worker
  def perform(%Oban.Job{args: %{"secret_id" => id}}) do
    case Repo.get(Secret, id) do
      nil ->
        Logger.debug("Segredo #{id} já foi consumido e não existe mais.")
        :ok

      secret ->
        Repo.delete!(secret)
        Logger.info("Segredo #{id} expirou e foi destruído pelo sistema.")
        :ok
    end
  end
end
