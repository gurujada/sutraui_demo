defmodule SutrauiDemoWeb.DocsPagesTest do
  use SutrauiDemoWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import SutraUI.Toast.Test

  for section <- SutrauiDemoWeb.Layouts.nav_items(), item <- section.items, !item[:external] do
    test "#{item.href} mounts", %{conn: conn} do
      {:ok, view, _html} = live(conn, unquote(item.href))
      assert has_element?(view, "#site-palette")
      assert has_element?(view, "#toast-group")
    end
  end

  test "server toasts are sent, updated and undone", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/docs/components/toast")

    view |> element("#send-info") |> render_click()
    assert_toast(view, :info, "A new version is available")

    view |> element("#send-upload") |> render_click()
    assert_toast(view, :info, "Uploading")
    send(view.pid, :uploaded)
    render(view)
    assert_toast(view, :success, "Uploaded")

    view |> element("#send-delete") |> render_click()
    render_click(view, "undo", %{})
    assert_toast(view, :success, "Message restored")
  end

  test "copying a snippet shows a toast", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/docs/components/button")
    render_hook(view, "show_toast", %{"title" => "Copied to clipboard"})
    assert_toast(view, :success, "Copied to clipboard")
  end

  test "only what this release adds is marked New" do
    new = for s <- SutrauiDemoWeb.Layouts.nav_items(), i <- s.items, i[:marker], do: i.label

    assert Enum.sort(new) == [
             "Async",
             "Chat",
             "Command Palette",
             "Confirm",
             "Date Picker",
             "Form Guard",
             "Rows For",
             "Sortable",
             "Time"
           ]
  end

  test "the best three of them have a flame" do
    hot =
      for s <- SutrauiDemoWeb.Layouts.nav_items(),
          i <- s.items,
          to_string(i[:marker]) =~ "🔥",
          do: i.label

    assert Enum.sort(hot) == ["Chat", "Command Palette", "Sortable"]
  end

  test "the confirm dialog sends its event with the extra field", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/docs/components/confirm")
    view |> element("#demo-retire-form") |> render_submit(%{"reason" => "Outdated"})
    assert_toast(view, :success, "Outdated")
  end

  test "invoice rows are added, reordered and removed", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/docs/components/rows-for")

    items = fn ->
      view
      |> render()
      |> LazyHTML.from_fragment()
      |> LazyHTML.query("#invoice [name$='[item]']")
      |> LazyHTML.attribute("value")
    end

    lines = %{"0" => %{"item" => "A", "price" => "1"}, "1" => %{"item" => "B", "price" => "2"}}
    change = &render_hook(view, "change", %{"invoice" => &1})

    change.(%{"lines" => lines, "lines_sort" => ["1", "0"], "lines_drop" => [""]})
    assert items.() == ["B", "A"]
    change.(%{"lines" => lines, "lines_sort" => ["0", "1"], "lines_drop" => ["0", ""]})
    assert items.() == ["B"]
  end

  test "a chat answer can be stopped", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/docs/components/chat")
    view |> element("#composer") |> render_submit(%{"message" => "Last train?"})
    assert has_element?(view, "#chat [data-from=user]", "Last train?")
    view |> element("#composer button[aria-label=Stop]") |> render_click()
    assert has_element?(view, "#composer button[aria-label=Send]")
  end

  test "people load, fail and load again", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/docs/components/async")
    assert render_async(view, 2_000) =~ "Asha Rao"
    render_click(view, "fail")
    assert render_async(view, 2_000) =~ "This did not load."
  end

  test "filter tabs and segmented keep the choice", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/docs/components/tabs")
    view |> element("#demo-filter-tabs button", "Mine") |> render_click()
    assert has_element?(view, "#demo-filter-tabs [data-state=active]", "Mine")
    view |> element("#demo-segmented-board") |> render_click()
    assert has_element?(view, "#demo-segmented [data-state=active]", "Board")
  end

  test "URL tabs open on the one in the address", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/docs/components/tabs?view=board")
    assert has_element?(view, "#demo-url-tabs-tab-board[aria-selected=true]")
    view |> element("#demo-url-tabs-tab-list") |> render_click()
    assert_patch(view, "/docs/components/tabs?view=list")
  end

  test "examples play one at a time, and leaving one ends it", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/docs/components/activity")
    play = fn -> :sys.get_state(view.pid).socket.assigns.play end
    assert play.().running == nil

    render_hook(view, "play_demo", %{"demo" => "agent"})
    render_hook(view, "play_demo", %{"demo" => "tools"})
    assert {:agent, ref} = play.().running
    assert play.().queue == [:tools]

    for _ <- 1..5, do: send(view.pid, {:demo_step, ref})
    render(view)
    assert has_element?(view, "#agent-step-2[data-status=error]")
    assert has_element?(view, "#agent-step-4[data-status=complete]")
    assert {:tools, _ref} = play.().running

    render_hook(view, "leave_demo", %{"demo" => "tools"})
    assert play.().running == nil
    refute has_element?(view, "#play-tools [data-status=pending]")

    view |> element("#play-agent button") |> render_click()
    assert has_element?(view, "#agent-step-0[data-status=running]")
  end

  test "an OTP field shows its error only once it is typed in", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/docs/components/input-otp")
    form = element(view, "#demo-otp-form")

    refute render_change(form, %{
             "login" => %{"email" => "a", "code" => "", "_unused_code" => ""}
           }) =~ "should be 6 digits"

    assert render_change(form, %{"login" => %{"email" => "a", "code" => "1"}}) =~
             "should be 6 digits"
  end
end
