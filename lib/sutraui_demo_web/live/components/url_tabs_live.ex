defmodule SutrauiDemoWeb.Components.UrlTabsLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "URL Tabs", visited: [])}
  end

  def handle_params(_params, _uri, socket) do
    tab = Atom.to_string(socket.assigns.live_action)

    {:noreply,
     assign(socket,
       tab: tab,
       visited: SutraUI.Tabs.visit(socket.assigns.visited, tab)
     )}
  end

  def render(assigns) do
    assigns = assign(assigns, :base, "/docs/components/url-tabs")

    ~H"""
    <Layouts.docs
      flash={@flash}
      current_path="/docs/components/url-tabs"
    >
      <.docs_header
        title="URL Tabs"
        description="Each tab has its own address, so a reload, a link or Back lands on the right one."
      />

      <.section_heading id="patch">In One LiveView</.section_heading>
      <.prose>
        Give each tab a
        <.inline_code>patch</.inline_code>
        and they are routes of one LiveView. The tab switches at once, and
        <.inline_code>handle_params</.inline_code>
        sets the <.inline_code>value</.inline_code>.
      </.prose>

      <.component_demo title="Course" code={patch_code()}>
        <div class="w-full max-w-xl space-y-3">
          <.tabs
            nonce={@csp_nonce}
            id="course-tabs"
            value={@tab}
            keep={@visited}
            label="Course sections"
            class="w-full"
          >
            <:tab value="overview" patch={@base}>Overview</:tab>
            <:tab value="members" patch={@base <> "/members"}>Members</:tab>
            <:tab value="notes" patch={@base <> "/notes"}>Notes</:tab>
            <:panel value="overview">
              <div class="space-y-2 p-4">
                <h3 class="font-medium">Overview</h3>
                <p class="text-sm text-muted-foreground">
                  Five weeks, forty learners, one cohort starting on Monday.
                </p>
              </div>
            </:panel>
            <:panel value="members">
              <div class="space-y-3 p-4">
                <h3 class="font-medium">Members</h3>
                <.avatar_group
                  id="course-members"
                  nonce={@csp_nonce}
                  label="Course members"
                  max={4}
                  people={[
                    %{name: "Asha Rao"},
                    %{name: "Vikram Nair"},
                    %{name: "Meera Iyer"},
                    %{name: "Rahul Shah"},
                    %{name: "Divya Menon"}
                  ]}
                />
              </div>
            </:panel>
            <:panel value="notes">
              <div class="space-y-2 p-4">
                <h3 class="font-medium">Notes</h3>
                <.input
                  id="course-note"
                  name="note"
                  label="Note"
                  value=""
                />
              </div>
            </:panel>
          </.tabs>
          <p class="text-sm text-muted-foreground">
            URL:
            <code id="url-tabs-path" class="font-mono text-xs">{@base <>
              if(@tab == "overview", do: "", else: "/" <> @tab)}</code>
          </p>
        </div>
      </.component_demo>

      <.prose>
        Write a note, go to Members and back: it is still there. Reload, and you are on the same tab.
      </.prose>

      <.section_heading id="navigate">Between LiveViews</.section_heading>
      <.prose>
        For separate LiveViews use
        <.inline_code>navigate</.inline_code>
        and leave the panels out. The tabs are then plain links.
      </.prose>

      <.component_demo title="Workbook" code={navigate_code()}>
        <div class="w-full max-w-xl">
          <.tabs nonce={@csp_nonce} id="workbook-nav" value="people" label="Workbook" class="w-full">
            <:tab value="overview" navigate="/docs/components/url-tabs/pages/overview">Overview</:tab>
            <:tab value="people" navigate="/docs/components/url-tabs/pages/people">People</:tab>
            <:tab value="billing" navigate="/docs/components/url-tabs/pages/billing">Billing</:tab>
          </.tabs>
        </div>
      </.component_demo>

      <.section_heading id="notes">Notes</.section_heading>
      <.list>
        <.list_item>
          <.inline_code>keep</.inline_code>
          leaves the panels already visited in the page.
          <.inline_code>SutraUI.Tabs.visit/2</.inline_code>
          collects them.
        </.list_item>
        <.list_item>
          Tabs without an address are on
          <.text_link
            navigate="/docs/components/tabs"
            label="Tabs"
          />.
        </.list_item>
      </.list>
    </Layouts.docs>
    """
  end

  defp patch_code do
    """
    # router
    live "/courses/:id", CourseLive, :overview
    live "/courses/:id/members", CourseLive, :members

    # LiveView
    def mount(_params, _session, socket), do: {:ok, assign(socket, visited: [])}

    def handle_params(_params, _uri, socket) do
      tab = Atom.to_string(socket.assigns.live_action)
      visited = SutraUI.Tabs.visit(socket.assigns.visited, tab)
      {:noreply, assign(socket, tab: tab, visited: visited)}
    end

    <.tabs id="course" value={@tab} keep={@visited} label="Course sections">
      <:tab value="overview" patch={~p"/courses/\#{@id}"}>Overview</:tab>
      <:tab value="members" patch={~p"/courses/\#{@id}/members"}>Members</:tab>
      <:panel value="overview">...</:panel>
      <:panel value="members">...</:panel>
    </.tabs>\
    """
  end

  defp navigate_code do
    """
    <.tabs id="workbook-nav" value="people" label="Workbook">
      <:tab value="overview" navigate={~p"/w/\#{@id}"}>Overview</:tab>
      <:tab value="people" navigate={~p"/w/\#{@id}/people"}>People</:tab>
      <:tab value="billing" navigate={~p"/w/\#{@id}/billing"}>Billing</:tab>
    </.tabs>\
    """
  end
end
