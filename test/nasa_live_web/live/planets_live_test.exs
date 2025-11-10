defmodule NasaLiveWeb.PlanetsLiveTest do
  use NasaLiveWeb.ConnCase
  import Phoenix.LiveViewTest

  test "mounts successfully", %{conn: conn} do
    {:ok, _view, html} = live(conn, "/")

    assert html =~ "Planets"
    assert html =~ "Equipment mass"
  end

  test "formats route correctly", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")

    # Add Mars to the route
    view |> element("div[phx-click='show_planet_select']") |> render_click()

    view
    |> form("form[phx-submit='select_planet']", %{"planet" => "Mars"})
    |> render_submit()

    html = render(view)
    assert html =~ "Launch - Earth"
    assert html =~ "Land - Mars"
    assert html =~ "Launch - Mars"
    assert html =~ "Land - Earth"
  end

  test "updates fuel when mass changes", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")

    # Set a valid mass
    view
    |> form("form", %{mass: "1000"})
    |> render_change()

    html = render(view)
    # Should show a numeric fuel value, not N/A
    refute html =~ "N/A"
    assert html =~ ~r/\d+/
  end
end
