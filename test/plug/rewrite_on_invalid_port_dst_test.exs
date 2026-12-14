defmodule Plug.RewriteOnInvalidPortDstTest do
  use ExUnit.Case, async: true
  import Plug.Test
  import Plug.Conn

  test "Plug.RewriteOn ignores negative, zero, and out-of-range (>65535) x-forwarded-port values" do
    for bad_port <- ["-1", "-443", "0", "65536", "99999"] do
      conn =
        conn(:get, "/")
        |> put_req_header("x-forwarded-port", bad_port)
        |> Plug.RewriteOn.call([:x_forwarded_port])

      assert conn.port == 80, "expected invalid port #{bad_port} to be ignored, got #{inspect(conn.port)}"
    end

    valid_conn =
      conn(:get, "/")
      |> put_req_header("x-forwarded-port", "65535")
      |> Plug.RewriteOn.call([:x_forwarded_port])

    assert valid_conn.port == 65535
  end
end
