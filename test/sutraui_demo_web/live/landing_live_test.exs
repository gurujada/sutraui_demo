defmodule SutrauiDemoWeb.LandingLiveTest do
  use SutrauiDemoWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import SutraUI.Toast.Test

  setup %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")
    %{view: view}
  end

  test "an order is opened, marked as ready and put back", %{view: view} do
    view |> element("#order-2 .desk-order-name") |> render_click()
    assert has_element?(view, ".desk-title", "The Seed Catalogue")

    view |> element("#desk button", "Mark as ready") |> render_click()
    assert_toast(view, :success, "The Seed Catalogue is ready")
    assert has_element?(view, "#order-2", "Ready")

    render_click(view, "undo", %{})
    assert has_element?(view, "#order-2", "Printing")
  end

  test "what is typed on the desk stays, and a stage nobody offers is ignored", %{view: view} do
    params = %{"stage" => "Lost", "due" => "2027-03-15", "note" => "Blue", "notify" => "false"}
    render_change(view, "edit", %{"order" => params})
    assert has_element?(view, "#order_note[value=Blue]")
    assert has_element?(view, "#order-1", "Sewing")
  end

  test "the last order cannot be cancelled", %{view: view} do
    for _ <- 1..5, do: render_click(view, "cancel", %{})

    assert view
           |> render()
           |> LazyHTML.from_fragment()
           |> LazyHTML.query(".desk-order")
           |> Enum.count() == 1
  end

  test "every name on the desk leads to a page", %{view: view} do
    html = view |> render() |> LazyHTML.from_fragment()

    for path <- html |> LazyHTML.query(".named-tag") |> LazyHTML.attribute("href") do
      info = Phoenix.Router.route_info(SutrauiDemoWeb.Router, "GET", path, "www.example.com")
      refute info.plug == SutrauiDemoWeb.NotFoundController, path
    end
  end
end
