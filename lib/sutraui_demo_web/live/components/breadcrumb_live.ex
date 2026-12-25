defmodule SutrauiDemoWeb.Components.BreadcrumbLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Breadcrumb")}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/breadcrumb">
      <.docs_header
        title="Breadcrumb"
        description="Displays the path to the current resource using a hierarchy of links."
      />

      <.component_demo title="Default" code={default_code()}>
        <.breadcrumb>
          <:item navigate="/">Home</:item>
          <:item navigate="/docs">Documentation</:item>
          <:item navigate="/docs/components">Components</:item>
          <:item>Breadcrumb</:item>
        </.breadcrumb>
      </.component_demo>

      <.section_heading id="separator">Separator Styles</.section_heading>
      <.prose>
        Use the
        <.inline_code>separator</.inline_code>
        prop to change the separator between items. Available options are
        <.inline_code>chevron</.inline_code>
        (default) and <.inline_code>slash</.inline_code>.
      </.prose>

      <.component_demo title="Chevron Separator" code={chevron_code()}>
        <.breadcrumb separator="chevron">
          <:item navigate="/">Home</:item>
          <:item navigate="/docs">Documentation</:item>
          <:item>Components</:item>
        </.breadcrumb>
      </.component_demo>

      <.component_demo title="Slash Separator" code={slash_code()}>
        <.breadcrumb separator="slash">
          <:item navigate="/">Home</:item>
          <:item navigate="/docs/components">Components</:item>
          <:item>Breadcrumb</:item>
        </.breadcrumb>
      </.component_demo>

      <.section_heading id="external-links">External Links</.section_heading>
      <.prose>
        Use the
        <.inline_code>href</.inline_code>
        attribute for external URLs.
      </.prose>

      <.component_demo title="External Link" code={external_code()}>
        <.breadcrumb>
          <:item href="https://github.com">GitHub</:item>
          <:item href="https://github.com/gurujada/sutra_ui">Sutra UI</:item>
          <:item>Repository</:item>
        </.breadcrumb>
      </.component_demo>
    </Layouts.docs>
    """
  end

  defp default_code do
    """
    <.breadcrumb>
      <:item navigate="/">Home</:item>
      <:item navigate="/docs">Documentation</:item>
      <:item navigate="/docs/components">Components</:item>
      <:item>Breadcrumb</:item>
    </.breadcrumb>\
    """
  end

  defp chevron_code do
    """
    <.breadcrumb separator="chevron">
      <:item navigate="/">Home</:item>
      <:item navigate="/docs">Documentation</:item>
      <:item>Components</:item>
    </.breadcrumb>\
    """
  end

  defp slash_code do
    """
    <.breadcrumb separator="slash">
      <:item navigate="/">Home</:item>
      <:item navigate="/docs/components">Components</:item>
      <:item>Breadcrumb</:item>
    </.breadcrumb>\
    """
  end

  defp external_code do
    """
    <.breadcrumb>
      <:item href="https://github.com">GitHub</:item>
      <:item href="https://github.com/gurujada/sutra_ui">Sutra UI</:item>
      <:item>Repository</:item>
    </.breadcrumb>\
    """
  end
end
