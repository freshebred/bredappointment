defmodule TymeslotWeb.BredkeyController do
  use TymeslotWeb, :controller
  import Ecto.Query
  alias Tymeslot.Auth
  alias Tymeslot.Auth.OAuth.UserRegistration
  alias Tymeslot.Infrastructure.Config
  alias Tymeslot.Repo
  alias TymeslotWeb.{Helpers.ClientIP, Plugs.ReturnTo, UserAuth}

  @issuer "https://auth.services.hgphnm.com"
  @cookie "__Host-bredkey_tx"
  @cookie_options [secure: true, http_only: true, same_site: "Lax", path: "/"]

  def start(conn, params) do
    with :ok <- Auth.check_social_rate_limit(:initiation, ClientIP.request_opts(conn)),
         {:ok, %{"url" => url, "transaction" => transaction}} <- sdk(%{action: :start}) do
      key = Base.url_encode64(:crypto.strong_rand_bytes(32), padding: false)
      now = DateTime.utc_now(:second)
      Repo.delete_all(from t in "bredkey_transactions", where: t.expires_at <= type(^now, :utc_datetime))
      Repo.insert_all("bredkey_transactions", [%{id: key, transaction: Map.put(transaction, "popup", params["popup"] == "1"), expires_at: DateTime.add(now, 600)}], log: false)
      conn |> put_resp_cookie(@cookie, key, [max_age: 600] ++ @cookie_options) |> redirect(external: url)
    else
      _ -> failed(conn)
    end
  end

  def callback(conn, _params) do
    conn = fetch_cookies(conn)
    key = conn.req_cookies[@cookie]
    conn = delete_resp_cookie(conn, @cookie, @cookie_options)
    now = DateTime.utc_now(:second)

    with :ok <- Auth.check_social_rate_limit(:callback, ClientIP.request_opts(conn)),
         true <- is_binary(key),
         {1, [transaction]} <- Repo.delete_all(from(t in "bredkey_transactions",
           where: t.id == ^key and t.expires_at > type(^now, :utc_datetime), select: t.transaction), log: false),
         {:ok, %{"sub" => sub, "email" => email} = claims} <- sdk(%{action: :callback, transaction: transaction, query: conn.query_string}),
         identity = %{provider_uid: @issuer <> "|" <> sub, email: email},
         {:ok, user} <- account(identity, claims),
         {:ok, conn, _token} <- UserAuth.create_session(conn, user) do
      {path, conn} = ReturnTo.pop(conn)
      if transaction["popup"] do
        html(conn, ~s(<!doctype html><html lang="en"><meta charset="utf-8"><title>Signed in · bredAppointment</title><p>Signed in with bredKey.</p><a href="/dashboard">Continue to dashboard</a><script src="/bredkey-complete.js" defer></script></html>))
      else
        redirect(conn, to: path || "/dashboard")
      end
    else
      _ -> failed(conn)
    end
  end

  defp account(identity, claims) do
    case UserRegistration.find_existing_user(:oauth, identity) do
      {:error, :not_found} ->
        if Config.registration_enabled?(), do: UserRegistration.create_oauth_user(:oauth, identity, %{full_name: claims["name"]}), else: {:error, :closed}
      result -> result
    end
  end

  defp failed(conn), do: conn |> put_flash(:error, "Sign-in could not be completed. Please try again with a verified bredKey account.") |> redirect(to: "/auth/login")

  defp sdk(input) do
    script = System.get_env("BREDKEY_SDK_SCRIPT", "/app/bredkey/login.mjs")
    port = Port.open({:spawn_executable, System.find_executable("node")}, [:binary, :exit_status, args: [script]])
    try do
      Port.command(port, [Jason.encode!(input), "\n"])
      read_result(port, "")
    after
      if Port.info(port), do: Port.close(port)
    end
  end

  defp read_result(port, acc) do
    receive do
      {^port, {:data, bytes}} -> read_result(port, acc <> bytes)
      {^port, {:exit_status, 0}} -> Jason.decode(acc)
      {^port, {:exit_status, _}} -> {:error, :provider}
    after
      45_000 -> {:error, :timeout}
    end
  end
end
