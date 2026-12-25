defmodule SutrauiDemoWeb.Components.DrawerLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Drawer")}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/drawer">
      <.docs_header title="Drawer" description="Navigation that slides in over the page." />

      <.component_demo title="Drawer" code={basic_code()}>
        <div class="demo-drawer-wrapper h-80! w-full rounded-lg border border-border">
          <div class="flex items-center gap-2 border-b border-border p-2">
            <.drawer_trigger for="nav-drawer" /> <span class="text-sm font-medium">Acme</span>
          </div>
          <.drawer id="nav-drawer">
            <:header><span class="text-sm font-semibold">Acme</span></:header>
            <.drawer_group label="Work">
              <.drawer_item href="#inbox" current>Inbox</.drawer_item>
              <.drawer_submenu label="Projects" open>
                <.drawer_item href="#active">Active</.drawer_item>
                <.drawer_item href="#archived">Archived</.drawer_item>
              </.drawer_submenu>
            </.drawer_group>
            <:footer>
              <ul>
                <.drawer_item href="#settings">Settings</.drawer_item>
              </ul>
            </:footer>
          </.drawer>
        </div>
      </.component_demo>
      <.prose>
        It is always over the page. For a sidebar that stays beside the content, lay one out yourself and use the drawer on narrow screens.
      </.prose>

      <.section_heading id="side">Side</.section_heading>

      <.component_demo title="Side" code={side_code()}>
        <div class="demo-drawer-wrapper h-80! w-full rounded-lg border border-border">
          <div class="flex items-center gap-2 border-b border-border p-2">
            <span class="flex-1"></span><.drawer_trigger
              for="filter-drawer"
              variant="outline"
              size="sm"
            >
              Filters
            </.drawer_trigger>
          </div>
          <.drawer id="filter-drawer" side="right" label="Filters">
            <.drawer_group label="Status">
              <.drawer_item href="#open">Open</.drawer_item>
              <.drawer_item href="#closed">Closed</.drawer_item>
            </.drawer_group>
          </.drawer>
        </div>
      </.component_demo>

      <.section_heading id="notes">Notes</.section_heading>
      <.list>
        <.list_item>
          The link of the page you are on is marked by itself. Set
          <.inline_code>current</.inline_code>
          for its section, such as Users while on one user.
        </.list_item>
        <.list_item>
          On a phone a tap on a link closes it.
          <.inline_code>data-keep-mobile-drawer-open</.inline_code>
          on the link keeps it open.
        </.list_item>
        <.list_item>
          <.inline_code>open</.inline_code>
          opens it at first on wide screens,
          <.inline_code>mobile_open</.inline_code>
          on phones.
        </.list_item>
      </.list>

      <.section_heading id="js">From JavaScript</.section_heading>
      <.code_block language="javascript" code={js_code()} />
    </Layouts.docs>
    """
  end

  defp basic_code do
    """
    <.drawer_trigger for="nav" />

    <.drawer id="nav">
      <:header>Acme</:header>
      <.drawer_group label="Work">
        <.drawer_item navigate={~p"/inbox"}>Inbox</.drawer_item>
        <.drawer_submenu label="Projects" open>
          <.drawer_item navigate={~p"/projects"}>Active</.drawer_item>
        </.drawer_submenu>
      </.drawer_group>
    </.drawer>\
    """
  end

  defp side_code do
    """
    <.drawer_trigger for="filters" variant="outline" size="sm">Filters</.drawer_trigger>
    <.drawer id="filters" side="right" label="Filters">...</.drawer>\
    """
  end

  defp js_code do
    """
    document.dispatchEvent(new CustomEvent("sutra-ui:drawer", {
      detail: {id: "nav", action: "open"} // or "close"; without an action it toggles
    }))\
    """
  end
end
