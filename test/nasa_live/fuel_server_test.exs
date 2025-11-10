defmodule NasaLive.FuelServerTest do
  use ExUnit.Case, async: true

  setup do
    {:ok, pid} = NasaLive.FuelServer.start_link()
    %{pid: pid}
  end

  describe "start_link/2" do
    test "starts with default initial state" do
      {:ok, pid} = NasaLive.FuelServer.start_link()
      assert NasaLive.FuelServer.sum(pid) == 0
    end

    test "starts with custom initial state" do
      {:ok, pid} = NasaLive.FuelServer.start_link(100)
      assert NasaLive.FuelServer.sum(pid) == 100
    end
  end

  describe "add/2" do
    test "adds value to state", %{pid: pid} do
      result = NasaLive.FuelServer.add(pid, 10)
      assert result == 10
      assert NasaLive.FuelServer.sum(pid) == 10
    end

    test "accumulates multiple additions", %{pid: pid} do
      NasaLive.FuelServer.add(pid, 10)
      NasaLive.FuelServer.add(pid, 20)
      NasaLive.FuelServer.add(pid, 30)
      assert NasaLive.FuelServer.sum(pid) == 60
    end

    test "handles float values", %{pid: pid} do
      NasaLive.FuelServer.add(pid, 10.5)
      NasaLive.FuelServer.add(pid, 20.3)
      assert NasaLive.FuelServer.sum(pid) == 30.8
    end
  end

  describe "sum/1" do
    test "returns current sum", %{pid: pid} do
      assert NasaLive.FuelServer.sum(pid) == 0
      NasaLive.FuelServer.add(pid, 50)
      assert NasaLive.FuelServer.sum(pid) == 50
    end
  end

  describe "reset/1" do
    test "resets state to zero", %{pid: pid} do
      NasaLive.FuelServer.add(pid, 100)
      assert NasaLive.FuelServer.sum(pid) == 100
      assert NasaLive.FuelServer.reset(pid) == :ok
      assert NasaLive.FuelServer.sum(pid) == 0
    end
  end
end
