defmodule Plug.Session.CookieLogFalseDstTest do
  use ExUnit.Case, async: true

  test "Plug.Session.COOKIE with log: false does not crash when signed cookie payload fails binary_to_term" do
    secret = String.duplicate("k", 64)
    opts = Plug.Session.COOKIE.init(signing_salt: "salt", log: false)
    conn = %Plug.Conn{secret_key_base: secret}
    key = Plug.Crypto.KeyGenerator.generate(secret, "salt", iterations: 1000, length: 32, digest: :sha256)
    bad_cookie = Plug.Crypto.MessageVerifier.sign("corrupt_etf_bytes", key)

    assert {:term, %{}} = Plug.Session.COOKIE.get(conn, bad_cookie, opts)
  end
end
