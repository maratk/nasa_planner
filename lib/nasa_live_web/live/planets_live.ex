defmodule NasaLiveWeb.PlanetsLive do
  @moduledoc """
  LiveView for managing planet routes in the NASA Live application.
  """
  use NasaLiveWeb, :live_view

  @earth "Earth"
  @initial_planets ~w[Mars Moon]
  @default_mass 0

  @impl true
  def mount(_params, _session, socket) do
    timeline_planets = [@earth, @earth]
    route = build_route(timeline_planets)
    fuel = calculate_fuel(@default_mass, route)

    {:ok,
     assign(socket,
       page_title: "Planets",
       mass: @default_mass,
       mass_input: Integer.to_string(@default_mass),
       mass_error: nil,
       show_planet_select: false,
       timeline_planets: timeline_planets,
       planets: @initial_planets,
       route: route,
       fuel: fuel
     )}
  end

  @impl true
  def handle_event("show_planet_select", _params, socket) do
    {:noreply, assign(socket, show_planet_select: true)}
  end

  @impl true
  def handle_event("select_planet", %{"planet" => ""}, socket) do
    {:noreply, socket}
  end

  @impl true
  def handle_event("select_planet", %{"planet" => planet}, socket) do
    %{timeline_planets: timeline_planets, mass: mass, mass_error: mass_error} = socket.assigns

    socket =
      case add_planet_to_timeline(planet, timeline_planets) do
        {:ok, updated_planets} ->
          route = build_route(updated_planets)
          fuel = if mass_error == nil, do: calculate_fuel(mass, route), else: nil

          assign(socket,
            timeline_planets: updated_planets,
            route: route,
            fuel: fuel,
            show_planet_select: false
          )

        {:error, :cannot_add_earth} ->
          assign(socket, show_planet_select: false)
      end

    {:noreply, socket}
  end

  @impl true
  def handle_event("cancel_select", _params, socket) do
    {:noreply, assign(socket, show_planet_select: false)}
  end

  @impl true
  def handle_event("remove_planet", %{"planet" => planet}, socket) do
    %{timeline_planets: timeline_planets, mass: mass, mass_error: mass_error} = socket.assigns
    updated_planets = remove_planet_from_timeline(planet, timeline_planets)
    route = build_route(updated_planets)
    fuel = if mass_error == nil, do: calculate_fuel(mass, route), else: nil

    socket = assign(socket, timeline_planets: updated_planets, route: route, fuel: fuel)
    {:noreply, socket}
  end

  @impl true
  def handle_event("update_mass", %{"mass" => mass_str}, socket) do
    socket =
      case validate_mass(mass_str) do
        {:ok, mass} ->
          socket
          |> assign(mass: mass, mass_input: mass_str, mass_error: nil)
          |> update_fuel_for_valid_mass(mass, socket.assigns.route)

        {:error, error_message} ->
          assign(socket, mass_input: mass_str, mass_error: error_message, fuel: nil)
      end

    {:noreply, socket}
  end

  defp update_fuel_for_valid_mass(socket, mass, route) do
    fuel = calculate_fuel(mass, route)
    assign(socket, fuel: fuel)
  end

  # Helper functions for templates

  def middle_planets(timeline_planets) when is_list(timeline_planets) do
    timeline_planets
    |> Enum.drop(1)
    |> Enum.drop(-1)
  end

  def planet_options(planets) when is_list(planets) do
    Enum.map(planets, &{&1, &1})
  end

  def earth, do: @earth

  def format_fuel(fuel) when is_integer(fuel) do
    Integer.to_string(fuel)
  end

  def format_fuel(_), do: "N/A"

  def format_route(route) when is_list(route) do
    route
    |> Enum.map(&format_route_step/1)
    |> Enum.join("\n")
  end

  def format_route(_), do: ""

  defp format_route_step({operation, planet}) when is_atom(operation) and is_binary(planet) do
    planet_title = String.capitalize(planet)
    operation_str = "#{operation}" |> String.capitalize()
    "#{operation_str} - #{planet_title}"
  end

  defp format_route_step(_), do: ""

  def planet_circle_class("Moon"), do: "bg-yellow-200"
  def planet_circle_class("Mars"), do: "bg-pink-200"
  def planet_circle_class(_), do: "bg-orange-500"

  def input_class(nil), do: "w-full input input-lg input-bordered"
  def input_class(_), do: "w-full input input-lg input-bordered input-error"

  # Private helper functions

  defp add_planet_to_timeline(@earth, _timeline_planets), do: {:error, :cannot_add_earth}

  defp add_planet_to_timeline(planet, timeline_planets) do
    updated_planets = List.insert_at(timeline_planets, length(timeline_planets) - 1, planet)
    {:ok, updated_planets}
  end

  defp remove_planet_from_timeline(planet, timeline_planets) do
    timeline_planets |> List.delete(planet)
  end

  defp build_route(timeline_planets) do
    middle = middle_planets(timeline_planets)
    earth_lower = String.downcase(@earth)

    [
      {:launch, earth_lower}
      | build_route_steps(middle)
    ] ++ [{:land, earth_lower}]
  end

  defp build_route_steps(middle_planets) do
    Enum.flat_map(middle_planets, fn planet ->
      planet_lower = String.downcase(planet)
      [{:land, planet_lower}, {:launch, planet_lower}]
    end)
  end

  defp calculate_fuel(mass, route) do
    NasaLive.RouteCalculator.calculate_fuel_for_route(mass, route)
  end

  defp validate_mass("") do
    {:error, "Mass cannot be empty"}
  end

  defp validate_mass(mass_str) when is_binary(mass_str) do
    trimmed = String.trim(mass_str)

    cond do
      trimmed == "" ->
        {:error, "Mass cannot be empty"}

      true ->
        case Integer.parse(trimmed) do
          {mass, ""} when mass >= 0 ->
            {:ok, mass}

          {mass, _} when mass < 0 ->
            {:error, "Mass must be non-negative"}

          {_mass, _remaining} ->
            {:error, "Invalid format: only integers are allowed"}

          :error ->
            {:error, "Mass must be an integer"}
        end
    end
  end

  defp validate_mass(_), do: {:error, "Invalid input"}
end
