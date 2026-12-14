defmodule Plug.ConnFetchCookiesRespOverrideDstTest do
  use ExUnit.Case, async: true
  import Plug.Test
  import Plug.Conn

  @secret String.duplicate("s", 64)

  test "fetch_cookies/2 with :signed and :encrypted preserves delete_resp_cookie and put_resp_cookie" do
    old_signed = Plug.Crypto.sign(@secret, "auth_cookie", %{user: :old}, keys: Plug.Keys)
    old_enc = Plug.Crypto.encrypt(@secret, "sec_cookie", %{role: :old}, keys: Plug.Keys)

    conn =
      conn(:get, "/")
      |> Map.put(:secret_key_base, @secret)
      |> put_req_header("cookie", "auth=#{old_signed}; sec=#{old_enc}")
      |> fetch_cookies(signed: ["auth"], encrypted: ["sec"])
      |> delete_resp_cookie("auth")
      |> put_resp_cookie("sec", %{role: :new}, encrypt: true)
      |> fetch_cookies(signed: ["auth"], encrypted: ["sec"])

    refute Map.has_key?(conn.cookies, "auth")
    assert conn.cookies["sec"] == %{role: :new}

    conn2 =
      conn(:get, "/")
      |> Map.put(:secret_key_base, @secret)
      |> put_req_header("cookie", "auth=#{old_signed}")
      |> delete_resp_cookie("auth")
      |> fetch_cookies(signed: ["auth"])

    refute Map.has_key?(conn2.cookies, "auth")

    conn3 =
      conn(:get, "/")
      |> Map.put(:secret_key_base, @secret)
      |> put_req_header("cookie", "auth=#{old_signed}")
      |> put_resp_cookie("auth", %{user: :new}, sign: true)
      |> fetch_cookies(signed: ["auth"])

    assert conn3.cookies["auth"] == %{user: :new}
  end
end
