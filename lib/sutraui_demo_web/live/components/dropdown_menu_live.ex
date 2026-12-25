defmodule SutrauiDemoWeb.Components.DropdownMenuLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Dropdown Menu", last: nil)}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/dropdown-menu">
      <.docs_header title="Dropdown Menu" description="Actions behind a button." />

      <.component_demo title="Account" code={account_code()}>
        <div class="grid justify-items-center gap-3">
          <.dropdown_menu id="account-menu" align="end">
            <:trigger>Asha Rao</:trigger>
            <.dropdown_label>Workspace</.dropdown_label>
            <.dropdown_item navigate="/docs/components">
              <.icon name="lucide-layout-grid" class="size-4 text-muted-foreground" /> Components
            </.dropdown_item>
            <.dropdown_item phx-click="do" phx-value-what="Invite" shortcut="⌘I">
              <.icon name="lucide-user-plus" class="size-4 text-muted-foreground" /> Invite
            </.dropdown_item>
            <.dropdown_item disabled>
              <.icon name="lucide-credit-card" class="size-4 text-muted-foreground" /> Billing
            </.dropdown_item>
            <.dropdown_separator />
            <.dropdown_item phx-click="do" phx-value-what="Log out" variant="destructive">
              <.icon name="lucide-log-out" class="size-4" /> Log out
            </.dropdown_item>
          </.dropdown_menu>
          <p :if={@last} class="text-sm text-muted-foreground">Chosen: {@last}</p>
        </div>
      </.component_demo>
      <.prose>
        An item with <.inline_code>navigate</.inline_code>,
        <.inline_code>patch</.inline_code>
        or
        <.inline_code>href</.inline_code>
        is a link.
        <.inline_code>shortcut</.inline_code>
        only shows the keys; the
        <.text_link navigate="/docs/components/command-palette" label="Command Palette" />
        is what listens for them.
      </.prose>

      <.section_heading id="trigger">Your Own Trigger</.section_heading>
      <.prose>
        The
        <.inline_code>:trigger</.inline_code>
        slot is already a button. Style it with
        <.inline_code>trigger_class</.inline_code>
        and drop the arrow with <.inline_code>chevron</.inline_code>.
      </.prose>

      <.component_demo title="Icon Trigger" code={trigger_code()}>
        <.dropdown_menu id="row-menu" trigger_class="btn-icon-ghost" chevron={false}>
          <:trigger>
            <.icon name="lucide-ellipsis" class="size-4" /><span class="sr-only">Actions for this row</span>
          </:trigger>
          <.dropdown_item phx-click="do" phx-value-what="Rename">Rename</.dropdown_item>
          <.dropdown_item phx-click="do" phx-value-what="Duplicate">Duplicate</.dropdown_item>
        </.dropdown_menu>
      </.component_demo>
    </Layouts.docs>
    """
  end

  def handle_event("do", %{"what" => what}, socket), do: {:noreply, assign(socket, last: what)}

  defp account_code do
    """
    <.dropdown_menu id="account-menu" align="end">
      <:trigger>Asha Rao</:trigger>
      <.dropdown_label>Workspace</.dropdown_label>
      <.dropdown_item navigate={~p"/members"}>Members</.dropdown_item>
      <.dropdown_item phx-click="invite" shortcut="⌘I">Invite</.dropdown_item>
      <.dropdown_item disabled>Billing</.dropdown_item>
      <.dropdown_separator />
      <.dropdown_item href={~p"/logout"} method="delete" variant="destructive">Log out</.dropdown_item>
    </.dropdown_menu>\
    """
  end

  defp trigger_code do
    """
    <.dropdown_menu id="row-menu" trigger_class="btn-icon-ghost" chevron={false}>
      <:trigger>
        <.icon name="lucide-ellipsis" class="size-4" /><span class="sr-only">Actions</span>
      </:trigger>
      <.dropdown_item phx-click="rename">Rename</.dropdown_item>
    </.dropdown_menu>\
    """
  end
end
