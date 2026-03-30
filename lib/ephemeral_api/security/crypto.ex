defmodule EphemeralApi.Security.Crypto do
  @moduledoc """
  Módulo de domínio responsável pela criptografia AES-256-GCM simétrica.
  Garante confidencialidade e integridade das mensagens efêmeras.
  """

  @secret_key :crypto.hash(:sha256, "sua_chave_mestra_secreta_aqui_123")

  @aad "ephemeral_api_secure_payload"

  @doc """
  Criptografa um texto em claro.
  Retorna uma string em Base64 contendo [IV(16 bytes) + Tag(16 bytes) + Ciphertext].
  """
  def encrypt(plaintext) when is_binary(plaintext) do
    iv = :crypto.strong_rand_bytes(16)

    {ciphertext, cipher_tag} =
      :crypto.crypto_one_time_aead(:aes_256_gcm, @secret_key, iv, plaintext, @aad, true)

    (iv <> cipher_tag <> ciphertext)
    |> Base.encode64()
  end

  @doc """
  Descriptografa uma string Base64 retornada pela função encrypt/1.
  Retorna {:ok, plaintext} ou {:error, :decryption_failed}.
  """
  def decrypt(base64_payload) when is_binary(base64_payload) do
    with {:ok, decoded} <- Base.decode64(base64_payload),
         <<iv::binary-size(16), tag::binary-size(16), ciphertext::binary>> <- decoded,
         plaintext when is_binary(plaintext) <- :crypto.crypto_one_time_aead(:aes_256_gcm, @secret_key, iv, ciphertext, @aad, tag, false) do

      {:ok, plaintext}
    else
      _error -> {:error, :decryption_failed}
    end
  end
end
