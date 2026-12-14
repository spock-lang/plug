defmodule Plug.Parsers.MultipartTimeoutDstTest do
  use ExUnit.Case, async: true
  import Plug.Test
  import Plug.Conn

  defmodule TimeoutAdapter do
    def read_req_body(:timeout_header, _opts), do: {:error, :timeout}
    def read_req_body({:part_then_timeout, body}, _opts), do: {:more, body, :timeout_body}
    def read_req_body(:timeout_body, _opts), do: {:error, :timeout}
  end

  test "multipart parser raises Plug.TimeoutError (408) on adapter timeout during header or file body read" do
    opts = Plug.Parsers.MULTIPART.init([])

    conn1 =
      %{conn(:post, "/") | adapter: {TimeoutAdapter, :timeout_header}}
      |> put_req_header("content-type", "multipart/form-data; boundary=abc")

    assert_raise Plug.TimeoutError, fn ->
      Plug.Parsers.MULTIPART.parse(conn1, "multipart", "form-data", %{}, opts)
    end

    part_hdr = ~s(--abc\r\ncontent-disposition: form-data; name="f"; filename="a.txt"\r\n\r\npartial)
    conn2 =
      %{conn(:post, "/") | adapter: {TimeoutAdapter, {:part_then_timeout, part_hdr}}}
      |> put_req_header("content-type", "multipart/form-data; boundary=abc")

    assert_raise Plug.TimeoutError, fn ->
      Plug.Parsers.MULTIPART.parse(conn2, "multipart", "form-data", %{}, opts)
    end
  end
end
