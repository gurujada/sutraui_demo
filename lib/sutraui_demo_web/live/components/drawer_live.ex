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
        <.drawer_trigger for="nav-drawer" variant="outline">
          <.icon name="lucide-menu" class="size-4" /> Open the drawer
        </.drawer_trigger>
      </.component_demo>
      <.drawer nonce={@csp_nonce} id="nav-drawer" label="Acme">
        <:header>
          <span class="flex size-6 items-center justify-center rounded-md bg-primary text-xs text-primary-foreground">
            A
          </span>
          Acme
        </:header>
        <.drawer_group>
          <.drawer_item href="#inbox" current>
            <.icon name="lucide-inbox" /> Inbox
            <.badge variant="secondary" class="ml-auto">12</.badge>
          </.drawer_item>
          <.drawer_item href="#calendar">
            <.icon name="lucide-calendar" /> Calendar
          </.drawer_item>
          <.drawer_item href="#people">
            <.icon name="lucide-users" /> People
          </.drawer_item>
        </.drawer_group>
        <.drawer_group label="Work">
          <.drawer_submenu label="Projects" open>
            <.drawer_item href="#website">Website</.drawer_item>
            <.drawer_item href="#handbook">Handbook</.drawer_item>
          </.drawer_submenu>
          <.drawer_item href="#archive">Archive</.drawer_item>
        </.drawer_group>
        <:footer>
          <ul>
            <.drawer_item href="#settings">
              <.icon name="lucide-settings" /> Settings
            </.drawer_item>
          </ul>
        </:footer>
      </.drawer>
      <.prose>
        It is for navigation, over the page. For a form or details at the side, use a
        <.text_link navigate="/docs/components/dialog" label="Dialog" />
        with <.inline_code>placement="side"</.inline_code>.
      </.prose>

      <.section_heading id="side">Side</.section_heading>

      <.component_demo title="Side" code={side_code()}>
        <div class="flex flex-wrap justify-center gap-3">
          <.drawer_trigger
            :for={side <- ~w(right top bottom)}
            for={"drawer-#{side}"}
            variant="outline"
          >
            {String.capitalize(side)}
          </.drawer_trigger>
        </div>
      </.component_demo>
      <.drawer
        :for={side <- ~w(right top bottom)}
        nonce={@csp_nonce}
        id={"drawer-#{side}"}
        side={side}
        label="Help"
      >
        <.drawer_group label="Learn">
          <.drawer_item navigate="/docs">Introduction</.drawer_item>
          <.drawer_item navigate="/docs/components">Components</.drawer_item>
        </.drawer_group>
        <.drawer_group label="Ask">
          <.drawer_item href="https://github.com/gurujada/sutra_ui/issues">
            Report a problem
          </.drawer_item>
        </.drawer_group>
      </.drawer>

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

    <.drawer id="nav" label="Acme">
      <.drawer_group>
        <.drawer_item navigate={~p"/inbox"}><.icon name="lucide-inbox" /> Inbox</.drawer_item>
      </.drawer_group>
      <.drawer_group label="Work">
        <.drawer_submenu label="Projects" open>
          <.drawer_item navigate={~p"/projects"}>Active</.drawer_item>
        </.drawer_submenu>
      </.drawer_group>
    </.drawer>\
    """
  end

  defp side_code do
    """
    <.drawer_trigger for="help" variant="outline">Help</.drawer_trigger>
    <.drawer id="help" side="right" label="Help">...</.drawer>\
    """
  end

  defp js_code do
    """
    document.dispatchEvent(new CustomEvent("sutra-ui:drawer", {
      detail: {id: "nav", action: "open"}
    }))
    // or "close"; without an action it toggles\
    """
  end
end
