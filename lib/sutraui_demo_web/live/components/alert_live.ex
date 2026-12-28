defmodule SutrauiDemoWeb.Components.AlertLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Alert")}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/alert">
      <.docs_header
        title="Alert"
        description="Displays a callout for important content, with semantic variants for different message types."
      />

      <.component_demo
        title="Default"
        code={
          ~s|<.alert>\n  <:title>Heads up!</:title>\n  <:description>Version 2 is out, with a faster search.</:description>\n</.alert>|
        }
      >
        <.alert>
          <:title>Heads up!</:title>
          <:description>Version 2 is out, with a faster search.</:description>
        </.alert>
      </.component_demo>

      <.section_heading id="destructive">Destructive</.section_heading>
      <.prose>
        Use the
        <.inline_code>variant="destructive"</.inline_code>
        for errors.
      </.prose>

      <.component_demo title="Destructive" code={destructive_code()}>
        <.alert variant="destructive">
          <:title>Error</:title>
          <:description>Your session has expired. Please log in again.</:description>
        </.alert>
      </.component_demo>

      <.section_heading id="status">Info, Success, Warning</.section_heading>

      <.component_demo title="Status" code={status_code()}>
        <div class="grid w-full gap-4">
          <.alert variant="info">
            <:title>The import runs overnight.</:title>
          </.alert>
          <.alert variant="success">
            <:title>Your changes are saved.</:title>
          </.alert>
          <.alert variant="warning">
            <:title>Your plan ends on Friday.</:title>
          </.alert>
        </div>
      </.component_demo>

      <.section_heading id="with-icon">With Icon</.section_heading>
      <.prose>
        Add an icon using the
        <.inline_code>:icon</.inline_code>
        slot for additional visual context.
      </.prose>

      <.component_demo title="With Icon" code={icon_code()}>
        <div class="space-y-4">
          <.alert>
            <:icon>
              <.icon name="lucide-info" class="size-4" />
            </:icon>
            <:title>Information</:title>
            <:description>This is an informational message for the user.</:description>
          </.alert>

          <.alert variant="destructive">
            <:icon>
              <.icon name="lucide-circle-x" class="size-4" />
            </:icon>
            <:title>Deletion Failed</:title>
            <:description>There was a problem deleting your file. Please try again.</:description>
          </.alert>
        </div>
      </.component_demo>

      <.section_heading id="title-only">Title Only</.section_heading>
      <.prose>
        The description slot is optional. Use title-only alerts for brief messages.
      </.prose>

      <.component_demo title="Title Only" code={title_only_code()}>
        <.alert>
          <:title>All systems operational.</:title>
        </.alert>
      </.component_demo>
    </Layouts.docs>
    """
  end

  defp destructive_code do
    """
    <.alert variant="destructive">
      <:title>Error</:title>
      <:description>Your session has expired. Please log in again.</:description>
    </.alert>\
    """
  end

  defp status_code do
    """
    <.alert variant="info"><:title>The import runs overnight.</:title></.alert>
    <.alert variant="success"><:title>Your changes are saved.</:title></.alert>
    <.alert variant="warning"><:title>Your plan ends on Friday.</:title></.alert>\
    """
  end

  defp icon_code do
    """
    <.alert>
      <:icon>
        <.icon name="lucide-info" class="size-4" />
      </:icon>
      <:title>Information</:title>
      <:description>This is an informational message.</:description>
    </.alert>\
    """
  end

  defp title_only_code do
    """
    <.alert>
      <:title>All systems operational.</:title>
    </.alert>\
    """
  end
end
