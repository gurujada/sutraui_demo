defmodule SutrauiDemoWeb.Components.PaginationLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Pagination", event_page: 1)}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/pagination">
      <.docs_header title="Pagination" description="Page numbers with previous and next." />

      <.component_demo title="In the URL" code={url_code()}>
        <.pagination page={@page} total_pages={20} path={&"/docs/components/pagination?page=#{&1}"} />
      </.component_demo>
      <.prose>
        With
        <.inline_code>path</.inline_code>
        the pages are links, so they open in a new tab and Back works. Read the page in <.inline_code>handle_params</.inline_code>.
      </.prose>

      <.section_heading id="event">An Event</.section_heading>

      <.component_demo title="Event" code={event_code()}>
        <.pagination page={@event_page} total_pages={4} on_page_change="page" />
      </.component_demo>

      <.section_heading id="count">Without a Count</.section_heading>
      <.prose>
        Counting a large table is slow. Fetch one row more than you show; if it came, there is a next page.
      </.prose>

      <.component_demo title="Without a Count" code={count_code()}>
        <.pagination page={@event_page} has_next={@event_page < 4} on_page_change="page" />
      </.component_demo>
      <.prose>
        <.inline_code>sibling_count</.inline_code>
        sets how many pages show around the current one. The
        <.inline_code>:previous</.inline_code>
        and
        <.inline_code>:next</.inline_code>
        slots replace the arrows.
      </.prose>
    </Layouts.docs>
    """
  end

  def handle_params(params, _uri, socket) do
    page =
      with p when is_binary(p) <- params["page"],
           {n, ""} when n in 1..20 <- Integer.parse(p),
           do: n,
           else: (_ -> 5)

    {:noreply, assign(socket, page: page)}
  end

  def handle_event("page", %{"page" => page}, socket) do
    {:noreply, assign(socket, event_page: String.to_integer(page))}
  end

  defp url_code do
    ~S"""
    <.pagination page={@page} total_pages={@total_pages} path={&~p"/posts?page=#{&1}"} />

    def handle_params(params, _uri, socket) do
      page = String.to_integer(params["page"] || "1")
      {:noreply, assign(socket, page: page, posts: Blog.list_posts(page))}
    end\
    """
  end

  defp event_code do
    """
    <.pagination page={@page} total_pages={4} on_page_change="page" />

    def handle_event("page", %{"page" => page}, socket) do
      {:noreply, assign(socket, page: String.to_integer(page))}
    end\
    """
  end

  defp count_code do
    """
    <.pagination page={@page} has_next={@has_next} on_page_change="page" />

    rows = Repo.all(from p in Post, limit: ^(per_page + 1), offset: ^offset)
    {posts, more} = Enum.split(rows, per_page)
    assign(socket, posts: posts, has_next: more != [])\
    """
  end
end
