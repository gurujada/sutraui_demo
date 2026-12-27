defmodule SutrauiDemoWeb.CSPTest do
  use SutrauiDemoWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  paths =
    ["/", "/docs/components", "/docs/components/url-tabs/pages/people", "/not-there"] ++
      for section <- SutrauiDemoWeb.Layouts.nav_items(),
          item <- section.items,
          !item[:external],
          do: item.href

  for path <- paths do
    test "#{path} works under the strict policy", %{conn: conn} do
      conn = get(conn, unquote(path))
      [policy] = get_resp_header(conn, "content-security-policy")
      assert policy =~ "style-src 'self';"
      assert policy =~ "img-src 'self' data:"
      [_, nonce] = Regex.run(~r/script-src 'self' 'nonce-([\w-]+)'/, policy)

      page = LazyHTML.from_document(conn.resp_body)
      assert page |> LazyHTML.query("[style]") |> Enum.empty?()

      inline = LazyHTML.query(page, "script:not([src])")
      assert Enum.count(inline) > 0
      assert Enum.all?(inline, &(LazyHTML.attribute(&1, "nonce") == [nonce]))

      for src <- page |> LazyHTML.query("img, script, source") |> LazyHTML.attribute("src") do
        assert src =~ ~r"^(/|data:)", "#{src} is on another site"
      end
    end
  end

  test "url tabs follow the address", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/docs/components/url-tabs")
    assert has_element?(view, "#course-tabs [role=tab][aria-selected=true]", "Overview")

    {:ok, view, _html} = live(conn, ~p"/docs/components/url-tabs/notes")
    assert has_element?(view, "#course-tabs [role=tab][aria-selected=true]", "Notes")
  end

  test "tabs between LiveViews mark the one that is open", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/docs/components/url-tabs/pages/people")
    assert has_element?(view, "#workbook-nav [aria-current=page]", "People")
  end
end
