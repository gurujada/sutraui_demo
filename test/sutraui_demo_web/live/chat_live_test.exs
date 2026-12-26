defmodule SutrauiDemoWeb.ChatLiveTest do
  use SutrauiDemoWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  setup %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/docs/components/chat")
    %{view: view}
  end

  test "an answer shows what it answers", %{view: view} do
    view |> element("#team-t2 button", "Answer") |> render_click()
    assert has_element?(view, "#team-composer .chat-context", "Two came back")

    view |> form("#team-composer", %{message: "On it"}) |> render_submit()
    assert has_element?(view, "#team .chat-message", "On it")
    assert has_element?(view, "#team .chat-quote", "Two came back")
    refute has_element?(view, "#team-composer .chat-context")
  end

  test "an edited message stays where it was", %{view: view} do
    view |> element("#team-t3 button", "Edit") |> render_click()
    assert has_element?(view, ~s(#team-composer[data-value="I will fix those today."]))

    view |> form("#team-composer", %{message: "Tonight"}) |> render_submit()
    assert has_element?(view, "#team-t3", "Tonight")
    assert has_element?(view, "#team-t3", "edited")
  end

  test "the cross leaves editing", %{view: view} do
    view |> element("#team-t3 button", "Edit") |> render_click()
    view |> element("#team-composer .chat-context button") |> render_click()
    refute has_element?(view, "#team-composer .chat-context")
  end
end
