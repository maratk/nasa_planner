defmodule NasaLive.FuelCalculator do
  @moduledoc """
  Module for calculating fuel requirements for launch and landing operations.
  """

  @doc """
  Calculate fuel required for a given mass, gravity, and operation.

  ## Examples

      iex> Nasa.FuelCalculator.fuel_for_mass(28801, 9.807, :launch)
      9278.0

      iex> Nasa.FuelCalculator.fuel_for_mass(1000, 1.62, :land)
      11.0

  """
  def fuel_for_mass(mass, gr, :launch) do
    precalc = mass * gr * 0.042

    if precalc < 33 do
      0
    else
      Float.floor(precalc) - 33
    end
  end

  def fuel_for_mass(mass, gr, :land) do
    precalc = mass * gr * 0.033

    if precalc < 42 do
      0
    else
      Float.floor(precalc) - 42
    end
  end

  @doc """
  Calculate total fuel for a leg (launch or land) using GenServer.

  This recursively calculates fuel including the fuel needed for the fuel itself.
  """
  def calculate_fuel_for_leg(mass, gr, operation) do
    NasaLive.FuelServer.reset()
    calculate_fuel_with_server(mass, gr, operation)
    NasaLive.FuelServer.sum()
  end

  defp calculate_fuel_with_server(mass, gr, op) do
    fuel = fuel_for_mass(mass, gr, op)

    if fuel > 0 do
      NasaLive.FuelServer.add(fuel)
      calculate_fuel_with_server(fuel, gr, op)
    end
  end
end
