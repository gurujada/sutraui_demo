defmodule SutrauiDemoWeb.TabsLiveTest do
  use SutrauiDemoWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  test "the segmented demo leaves the URL tabs alone", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/docs/components/tabs?view=board")
    tab = "#demo-url-tabs [aria-selected=true]"
    assert has_element?(view, tab, "Board")

    render_hook(view, "view", %{"value" => "calendar"})
    assert has_element?(view, tab, "Board")
    assert has_element?(view, ~s(#demo-segmented input[value="calendar"][checked]))
  end
end
