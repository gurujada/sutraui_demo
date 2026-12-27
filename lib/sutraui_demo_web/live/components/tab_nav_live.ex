defmodule SutrauiDemoWeb.Components.TabNavLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Tab Nav", active_tab: "about")}
  end

  def handle_params(params, _uri, socket) do
    tab = params["tab"] || "about"
    {:noreply, assign(socket, active_tab: tab)}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/tab-nav">
      <.docs_header
        title="Tab Nav"
        description="Tabs that are pages. On a phone they fold into a menu."
      />

      <.component_demo title="Default" code={default_code()}>
        <.tab_nav nonce={@csp_nonce} id="tab-nav-demo">
          <:tab patch="/docs/components/tab-nav?tab=about" active={@active_tab == "about"}>
            About
          </:tab>
          <:tab patch="/docs/components/tab-nav?tab=members" active={@active_tab == "members"}>
            Members
          </:tab>
          <:tab patch="/docs/components/tab-nav?tab=settings" active={@active_tab == "settings"}>
            Settings
          </:tab>
        </.tab_nav>
      </.component_demo>

      <.prose>
        Each tab is a link, so set
        <.inline_code>active</.inline_code>
        from the URL in <.inline_code>handle_params</.inline_code>. For panels on one page, with or
        without a URL, use <.text_link navigate="/docs/components/tabs" label="Tabs" />.
      </.prose>

      <.section_heading id="with-icons">With Icons</.section_heading>
      <.prose>
        <.inline_code>collapse="never"</.inline_code>
        keeps the row on a phone too.
      </.prose>

      <.component_demo title="With Icons" code={icons_code()}>
        <.tab_nav nonce={@csp_nonce} id="tab-nav-icons-demo" collapse="never">
          <:tab patch="/docs/components/tab-nav?tab=about" active={@active_tab == "about"}>
            <.icon name="lucide-info" class="size-4 mr-2" /> About
          </:tab>
          <:tab patch="/docs/components/tab-nav?tab=members" active={@active_tab == "members"}>
            <.icon name="lucide-users" class="size-4 mr-2" /> Members
          </:tab>
          <:tab patch="/docs/components/tab-nav?tab=settings" active={@active_tab == "settings"}>
            <.icon name="lucide-settings" class="size-4 mr-2" /> Settings
          </:tab>
        </.tab_nav>
      </.component_demo>
    </Layouts.docs>
    """
  end

  defp default_code do
    """
    <.tab_nav id="org-tabs">
      <:tab patch={~p"/orgs/\#{@org.id}"} active={@active_tab == :about}>
        About
      </:tab>
      <:tab patch={~p"/orgs/\#{@org.id}/members"} active={@active_tab == :members}>
        Members
      </:tab>
      <:tab patch={~p"/orgs/\#{@org.id}/settings"} active={@active_tab == :settings}>
        Settings
      </:tab>
    </.tab_nav>\
    """
  end

  defp icons_code do
    """
    <.tab_nav id="profile-tabs" collapse="never">
      <:tab patch={~p"/about"} active={true}>
        <.icon name="lucide-info" class="size-4 mr-2" />
        About
      </:tab>
      <:tab patch={~p"/members"} active={false}>
        <.icon name="lucide-users" class="size-4 mr-2" />
        Members
      </:tab>
    </.tab_nav>\
    """
  end
end
