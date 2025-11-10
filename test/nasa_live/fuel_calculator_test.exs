defmodule NasaLive.FuelCalculatorTest do
  use ExUnit.Case, async: false

  describe "fuel_for_mass/3" do
    test "calculates fuel for launch operation" do
      # 28801 * 9.807 * 0.042 = 11862.96, floor = 11862, result = 11862 - 33 = 11829
      assert NasaLive.FuelCalculator.fuel_for_mass(28801, 9.807, :launch) == 11829.0
    end

    test "calculates fuel for land operation" do
      # Example from doctest: 1000 * 1.62 * 0.033 = 53.46, floor - 42 = 11
      assert NasaLive.FuelCalculator.fuel_for_mass(1000, 1.62, :land) == 11.0
    end

    test "returns 0 for launch when precalc is less than 33" do
      # Small mass that results in precalc < 33
      assert NasaLive.FuelCalculator.fuel_for_mass(100, 1.0, :launch) == 0
    end

    test "returns 0 for land when precalc is less than 42" do
      # Small mass that results in precalc < 42
      assert NasaLive.FuelCalculator.fuel_for_mass(100, 1.0, :land) == 0
    end

    test "calculates fuel for launch with mars gravity" do
      result = NasaLive.FuelCalculator.fuel_for_mass(1000, 3.711, :launch)
      assert is_float(result)
      assert result >= 0
    end

    test "calculates fuel for land with mars gravity" do
      result = NasaLive.FuelCalculator.fuel_for_mass(1000, 3.711, :land)
      assert is_float(result)
      assert result >= 0
    end
  end

  describe "calculate_fuel_for_leg/3" do
    test "calculates total fuel including fuel for fuel recursively" do
      result = NasaLive.FuelCalculator.calculate_fuel_for_leg(1000, 9.807, :launch)
      assert is_float(result)
      assert result >= 0
    end

    test "calculates total fuel for land operation" do
      result = NasaLive.FuelCalculator.calculate_fuel_for_leg(1000, 1.62, :land)
      assert is_float(result)
      assert result >= 0
    end

    test "returns 0 when fuel requirement is too small" do
      result = NasaLive.FuelCalculator.calculate_fuel_for_leg(10, 1.0, :launch)
      assert result == 0.0
    end
  end
end
