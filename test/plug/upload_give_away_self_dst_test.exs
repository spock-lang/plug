defmodule Plug.UploadGiveAwaySelfDstTest do
  use ExUnit.Case, async: true

  test "Plug.Upload.give_away/3 to self preserves ownership and cleans up file on process exit" do
    parent = self()
    pid = spawn(fn ->
      {:ok, path} = Plug.Upload.random_file("self_give_away")
      assert :ok = Plug.Upload.give_away(path, self())
      owned = Enum.any?(:ets.lookup(Plug.Upload.Path, self()), fn {_, p} -> p == path end)
      send(parent, {:path, path, owned})
    end)

    ref = Process.monitor(pid)
    assert_receive {:path, path, owned}
    assert_receive {:DOWN, ^ref, :process, ^pid, :normal}

    on_exit(fn -> File.rm(path) end)
    assert owned, "expected give_away to self to preserve ETS ownership"

    # Wait briefly for Plug.Upload monitor cleanup
    Enum.find(1..40, fn _ ->
      if File.exists?(path), do: (Process.sleep(10); false), else: true
    end)
    refute File.exists?(path)
  end
end
