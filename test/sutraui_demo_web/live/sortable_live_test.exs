defmodule SutrauiDemoWeb.SortableLiveTest do
  use SutrauiDemoWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import SutraUI.Toast.Test

  setup %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/docs/components/sortable")
    %{view: view}
  end

  defp order(view, id) do
    view
    |> render()
    |> LazyHTML.from_fragment()
    |> LazyHTML.query("##{id}")
    |> LazyHTML.attribute("data-order")
  end

  test "a chapter moves to its new place", %{view: view} do
    move = %{"id" => "3", "to" => 1, "ids" => ~w(0 3 1 2)}
    view |> element("#chapters") |> render_hook("move_chapter", move)
    assert order(view, "chapters") == [~s(["0","3","1","2"])]
  end

  test "what is not in the list changes nothing", %{view: view} do
    view
    |> element("#chapters")
    |> render_hook("move_chapter", %{"id" => "99", "to" => 0, "ids" => []})

    assert order(view, "chapters") == [~s(["0","1","2","3"])]
  end

  test "the cover stays first", %{view: view} do
    view
    |> element("#pages")
    |> render_hook("move_page", %{"id" => "2", "to" => 0, "ids" => ~w(2 0 1 3)})

    assert_toast(view, :error, "The cover stays first")
    assert order(view, "pages") == [~s(["0","1","2","3"])]
  end
end
