defmodule NasaLive.RouteCalculator do
  @moduledoc """
  Module for calculating fuel requirements for entire routes.

  Returns the total fuel required for the given route.
  Route is a list of tuples, where the first element is the operation (:launch or :land) and
  the second element is the planet name.
  """

  @gravity %{
    earth: 9.807,
    moon: 1.62,
    mars: 3.711
  }

  @doc """
  Calculate fuel for the given route.

  ## Examples

      iex> NasaLive.RouteCalculator.calculate_fuel_for_route(28801, [{:launch, "earth"}, {:land, "moon"}, {:launch, "moon"}, {:land, "earth"}])
      51898

  """
  def calculate_fuel_for_route(mass, route)
      when is_number(mass) and is_list(route) and length(route) > 0 do
    reversed_route = Enum.reverse(route)
    fuel = calculate_fuel_for_legs(mass, 0, reversed_route)
    trunc(fuel)
  end

  def calculate_fuel_for_route(_, _), do: :ok

  @doc """
  Calculate fuel for all legs in a route.

  Processes the route in reverse order and accumulates fuel for each leg.
  """
  def calculate_fuel_for_legs(_mass, sum, []) do
    sum
  end

  def calculate_fuel_for_legs(mass, sum, reversed_route) do
    planet_str = reversed_route |> hd() |> elem(1)
    planet = String.to_existing_atom(planet_str)
    operation = reversed_route |> hd() |> elem(0)

    fuel = fuel_for(mass, planet, operation)

    calculate_fuel_for_legs(mass + fuel, sum + fuel, tl(reversed_route))
  end

  @doc """
  Calculate fuel for a single operation (launch or land) on a planet.
  """
  def fuel_for(mass, planet, operation) do
    gravity = get_gravity(planet)
    NasaLive.FuelCalculator.calculate_fuel_for_leg(mass, gravity, operation)
  end

  # Private helper function to get gravity constant for a planet
  defp get_gravity(planet) when is_atom(planet) do
    @gravity[planet] || 1.0
  end

  defp get_gravity(_), do: 1.0
end
