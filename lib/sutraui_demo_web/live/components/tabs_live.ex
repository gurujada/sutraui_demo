defmodule SutrauiDemoWeb.Components.TabsLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Tabs", view: "list", shape: "list", filter: "all")}
  end

  def handle_event("view", %{"value" => view}, socket),
    do: {:noreply, assign(socket, shape: view)}

  def handle_event("filter", %{"filter" => filter}, socket),
    do: {:noreply, assign(socket, filter: filter)}

  def handle_params(params, _uri, socket) do
    view = if params["view"] == "board", do: "board", else: "list"
    {:noreply, assign(socket, view: view)}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/tabs">
      <.docs_header
        title="Tabs"
        description="Tabbed interface with client-side switching and full keyboard navigation."
      />

      <.component_demo title="Basic Tabs" code={basic_code()}>
        <.tabs nonce={@csp_nonce} id="demo-tabs-1" default_value="account" class="w-full max-w-md">
          <:tab value="account">Account</:tab>
          <:tab value="password">Password</:tab>
          <:tab value="settings">Settings</:tab>
          <:panel value="account">
            <div class="p-4 space-y-2">
              <h3 class="font-medium">Account Settings</h3>
              <p class="text-sm text-muted-foreground">
                Manage your account preferences and information.
              </p>
            </div>
          </:panel>
          <:panel value="password">
            <div class="p-4 space-y-2">
              <h3 class="font-medium">Password Settings</h3>
              <p class="text-sm text-muted-foreground">
                Change your password and security settings.
              </p>
            </div>
          </:panel>
          <:panel value="settings">
            <div class="p-4 space-y-2">
              <h3 class="font-medium">App Settings</h3>
              <p class="text-sm text-muted-foreground">
                Configure application preferences.
              </p>
            </div>
          </:panel>
        </.tabs>
      </.component_demo>

      <.section_heading id="disabled">With Disabled Tab</.section_heading>
      <.prose>
        Individual tabs can be disabled.
      </.prose>

      <.component_demo title="Disabled Tab" code={disabled_code()}>
        <.tabs nonce={@csp_nonce} id="demo-tabs-2" default_value="tab1" class="w-full max-w-md">
          <:tab value="tab1">Active</:tab>
          <:tab value="tab2" disabled>Disabled</:tab>
          <:tab value="tab3">Also Active</:tab>
          <:panel value="tab1">
            <div class="p-4">
              <p class="text-sm text-muted-foreground">First tab content.</p>
            </div>
          </:panel>
          <:panel value="tab2">
            <div class="p-4">
              <p class="text-sm text-muted-foreground">This tab is disabled.</p>
            </div>
          </:panel>
          <:panel value="tab3">
            <div class="p-4">
              <p class="text-sm text-muted-foreground">Third tab content.</p>
            </div>
          </:panel>
        </.tabs>
      </.component_demo>

      <.section_heading id="url">In the URL</.section_heading>
      <.prose>
        Give each tab a
        <.inline_code>patch</.inline_code>
        and a reload, a link or Back lands on the right one. It still switches at once.
      </.prose>

      <.component_demo title="URL Tabs" code={url_code()}>
        <.tabs nonce={@csp_nonce} id="demo-url-tabs" value={@view} keep class="w-full max-w-md">
          <:tab value="list" patch="/docs/components/tabs?view=list">List</:tab>
          <:tab value="board" patch="/docs/components/tabs?view=board">Board</:tab>
          <:panel value="list">
            <p class="pt-3 text-sm text-muted-foreground">Everything in one list.</p>
          </:panel>
          <:panel value="board">
            <p class="pt-3 text-sm text-muted-foreground">One column for each status.</p>
          </:panel>
        </.tabs>
      </.component_demo>

      <.list>
        <.list_item>
          Only the open panel is rendered.
          <.inline_code>keep</.inline_code>
          renders them all, so what was typed in one is still there.
        </.list_item>
        <.list_item>
          For separate LiveViews use
          <.inline_code>navigate</.inline_code>
          and leave the panels out, as on
          <.text_link
            navigate="/docs/components/url-tabs"
            label="URL Tabs"
          />.
        </.list_item>
      </.list>

      <.section_heading id="segmented">Segmented</.section_heading>
      <.prose>
        <.inline_code>.segmented</.inline_code>
        is one choice out of a few: a real radio group, for a form or on its own.
      </.prose>

      <.component_demo title="Segmented" code={segmented_code()}>
        <.segmented id="demo-segmented" label="View" value={@shape} click="view">
          <:option value="list" label="List"></:option>
          <:option value="board" label="Board"></:option>
          <:option value="calendar" label="Calendar"></:option>
        </.segmented>
      </.component_demo>

      <.section_heading id="filter-tabs">Filter Tabs</.section_heading>
      <.prose>
        <.inline_code>.filter_tabs</.inline_code>
        is a row of filters with counts. Each one is a link or a button.
      </.prose>

      <.component_demo title="Filter Tabs" code={filter_code()}>
        <.filter_tabs id="demo-filter-tabs" label="Tasks">
          <:item label="All" count={12} active={@filter == "all"} click="filter" value="all"></:item>
          <:item label="Mine" count={4} active={@filter == "mine"} click="filter" value="mine">
          </:item>
          <:item
            label="Waiting"
            count={1}
            active={@filter == "waiting"}
            click="filter"
            value="waiting"
          >
          </:item>
        </.filter_tabs>
      </.component_demo>
    </Layouts.docs>
    """
  end

  defp basic_code do
    """
    <.tabs id="my-tabs" default_value="account">
      <:tab value="account">Account</:tab>
      <:tab value="password">Password</:tab>
      <:tab value="settings">Settings</:tab>
      <:panel value="account">
        <p>Account content here.</p>
      </:panel>
      <:panel value="password">
        <p>Password content here.</p>
      </:panel>
      <:panel value="settings">
        <p>Settings content here.</p>
      </:panel>
    </.tabs>\
    """
  end

  defp url_code do
    """
    <.tabs id="views" value={@view} keep>
      <:tab value="list" patch={~p"/tasks?view=list"}>List</:tab>
      <:tab value="board" patch={~p"/tasks?view=board"}>Board</:tab>
      <:panel value="list">...</:panel>
      <:panel value="board">...</:panel>
    </.tabs>

    def handle_params(params, _uri, socket) do
      view = if params["view"] == "board", do: "board", else: "list"
      {:noreply, assign(socket, view: view)}
    end\
    """
  end

  defp segmented_code do
    """
    <.segmented id="view" label="View" value={@view} click="view">
      <:option value="list" label="List"></:option>
      <:option value="board" label="Board"></:option>
      <:option value="calendar" label="Calendar"></:option>
    </.segmented>\
    """
  end

  defp filter_code do
    """
    <.filter_tabs id="tasks" label="Tasks">
      <:item label="All" count={12} active={@filter == "all"} patch="/tasks"></:item>
      <:item label="Mine" count={4} active={@filter == "mine"} patch="/tasks?filter=mine"></:item>
    </.filter_tabs>\
    """
  end

  defp disabled_code do
    """
    <.tabs id="my-tabs" default_value="tab1">
      <:tab value="tab1">Active</:tab>
      <:tab value="tab2" disabled>Disabled</:tab>
      <:tab value="tab3">Also Active</:tab>
      <:panel value="tab1">First tab content.</:panel>
      <:panel value="tab2">Disabled tab content.</:panel>
      <:panel value="tab3">Third tab content.</:panel>
    </.tabs>\
    """
  end
end
