defmodule NasaLive.RouteCalculatorTest do
  use ExUnit.Case, async: true

  describe "calculate_fuel_for_route/2" do
    test "calculates fuel for complete route" do
      route = [
        {:launch, "earth"},
        {:land, "moon"},
        {:launch, "moon"},
        {:land, "earth"}
      ]

      result = NasaLive.RouteCalculator.calculate_fuel_for_route(28801, route)
      assert result == 51898
      assert is_integer(result)
    end

    test "returns :ok for invalid mass" do
      route = [{:launch, "earth"}]
      assert NasaLive.RouteCalculator.calculate_fuel_for_route("invalid", route) == :ok
    end

    test "returns :ok for empty route" do
      assert NasaLive.RouteCalculator.calculate_fuel_for_route(1000, []) == :ok
    end

    test "returns :ok for non-list route" do
      assert NasaLive.RouteCalculator.calculate_fuel_for_route(1000, "not a list") == :ok
    end

    test "calculates fuel for single leg route" do
      route = [{:launch, "earth"}]
      result = NasaLive.RouteCalculator.calculate_fuel_for_route(1000, route)
      assert is_integer(result)
      assert result >= 0
    end
  end

  describe "fuel_for/3" do
    test "calculates fuel for a planet operation" do
      result = NasaLive.RouteCalculator.fuel_for(1000, :earth, :launch)
      assert is_float(result)
      assert result >= 0
    end
  end
end
