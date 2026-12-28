defmodule SutrauiDemoWeb.Components.DropdownMenuLive do
  use SutrauiDemoWeb, :live_view

  alias SutraUI.Toast

  @files [{"Budget.xlsx", "2 MB"}, {"Notes.md", "4 KB"}]
  @sorts ["Newest first", "Oldest first", "Name"]

  def mount(_params, _session, socket) do
    {:ok,
     assign(socket,
       page_title: "Dropdown Menu",
       sort: hd(@sorts),
       sorts: @sorts,
       files: @files
     )}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/dropdown-menu">
      <.docs_header title="Dropdown Menu" description="Actions behind a button." />

      <.component_demo title="Account" code={account_code()}>
        <div class="grid justify-items-center gap-3">
          <.dropdown_menu nonce={@csp_nonce} id="account-menu" align="end" menu_class="w-56">
            <:trigger>Asha Rao</:trigger>
            <.dropdown_label>
              asha@example.com
            </.dropdown_label>
            <.dropdown_item navigate="/docs/components">
              <.icon name="lucide-layout-grid" class="size-4" /> Components
            </.dropdown_item>
            <.dropdown_item phx-click="do" phx-value-what="Invite" shortcut="⌘I">
              <.icon name="lucide-user-plus" class="size-4" /> Invite
            </.dropdown_item>
            <.dropdown_item disabled>
              <.icon name="lucide-credit-card" class="size-4" /> Billing
            </.dropdown_item>
            <.dropdown_separator />
            <.dropdown_item phx-click="do" phx-value-what="Log out" variant="destructive">
              <.icon name="lucide-log-out" class="size-4" /> Log out
            </.dropdown_item>
          </.dropdown_menu>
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
        slot is already a button. Give it any
        <.text_link navigate="/docs/components/button" label="Button" /> class with
        <.inline_code>trigger_class</.inline_code>
        and drop the arrow with <.inline_code>chevron</.inline_code>.
      </.prose>

      <.component_demo title="Rows" code={trigger_code()}>
        <ul class="w-full max-w-sm divide-y divide-border rounded-lg border border-border">
          <li :for={{name, size} <- @files} class="flex items-center gap-3 py-2 pr-2 pl-4 text-sm">
            <.icon name="lucide-file-text" class="size-4 text-muted-foreground" />
            <span class="min-w-0 flex-1 truncate">{name}</span>
            <span class="text-xs text-muted-foreground">{size}</span>
            <.dropdown_menu
              nonce={@csp_nonce}
              id={"file-#{Path.rootname(name)}"}
              trigger_class="btn-sm-icon-ghost"
              chevron={false}
              align="end"
            >
              <:trigger>
                <.icon name="lucide-ellipsis" class="size-4" />
                <span class="sr-only">Actions for {name}</span>
              </:trigger>
              <.dropdown_item phx-click="do" phx-value-what={"Rename #{name}"}>Rename</.dropdown_item>
              <.dropdown_item phx-click="do" phx-value-what={"Duplicate #{name}"}>
                Duplicate
              </.dropdown_item>
              <.dropdown_separator />
              <.dropdown_item
                phx-click="do"
                phx-value-what={"Delete #{name}"}
                variant="destructive"
                data-confirm={"Delete #{name}?"}
              >
                Delete
              </.dropdown_item>
            </.dropdown_menu>
          </li>
        </ul>
      </.component_demo>

      <.component_demo title="Buttons" code={buttons_code()}>
        <div class="flex flex-wrap items-center justify-center gap-3">
          <.dropdown_menu nonce={@csp_nonce} id="new-menu" trigger_class="btn">
            <:trigger>New</:trigger>
            <.dropdown_item phx-click="do" phx-value-what="Document">
              <.icon name="lucide-file-text" class="size-4" /> Document
            </.dropdown_item>
            <.dropdown_item phx-click="do" phx-value-what="Folder">
              <.icon name="lucide-folder" class="size-4" /> Folder
            </.dropdown_item>
          </.dropdown_menu>

          <div class="flex">
            <.button variant="secondary" class="rounded-e-none" phx-click="do" phx-value-what="Save">
              Save
            </.button>
            <.dropdown_menu
              nonce={@csp_nonce}
              id="save-menu"
              trigger_class="btn-icon-secondary rounded-s-none border-s border-background"
              chevron={false}
              align="end"
            >
              <:trigger>
                <.icon name="lucide-chevron-down" class="size-4" />
                <span class="sr-only">More ways to save</span>
              </:trigger>
              <.dropdown_item phx-click="do" phx-value-what="Save as draft">
                Save as draft
              </.dropdown_item>
              <.dropdown_item phx-click="do" phx-value-what="Save a copy">Save a copy</.dropdown_item>
            </.dropdown_menu>
          </div>

          <.dropdown_menu
            nonce={@csp_nonce}
            id="avatar-menu"
            trigger_class="btn-icon-ghost rounded-full"
            chevron={false}
            align="end"
          >
            <:trigger>
              <.avatar initials="AR" size="sm" /><span class="sr-only">Your account</span>
            </:trigger>
            <.dropdown_item navigate="/docs/components/avatar">Avatar</.dropdown_item>
            <.dropdown_item navigate="/docs/components/button">Button</.dropdown_item>
          </.dropdown_menu>
        </div>
      </.component_demo>

      <.section_heading id="choice">The Current Choice</.section_heading>
      <.prose>
        Mark it with a check. In a form, use a
        <.text_link navigate="/docs/components/select" label="Select" />.
      </.prose>

      <.component_demo title="Sort" code={choice_code()}>
        <.dropdown_menu nonce={@csp_nonce} id="sort-menu" menu_class="w-44">
          <:trigger>{@sort}</:trigger>
          <.dropdown_item :for={sort <- @sorts} phx-click="sort" phx-value-by={sort}>
            {sort}
            <.icon :if={sort == @sort} name="lucide-check" class="ml-auto size-4" />
          </.dropdown_item>
        </.dropdown_menu>
      </.component_demo>

      <.section_heading id="side">Side and Align</.section_heading>
      <.prose>It turns to the other side when there is no room.</.prose>

      <.component_demo title="Side and Align" code={side_code()}>
        <div class="flex flex-wrap justify-center gap-3">
          <.dropdown_menu
            :for={
              {side, align} <- [
                {"bottom", "start"},
                {"bottom", "end"},
                {"top", "center"},
                {"right", "start"}
              ]
            }
            nonce={@csp_nonce}
            id={"side-#{side}-#{align}"}
            side={side}
            align={align}
            chevron={false}
          >
            <:trigger>{side}, {align}</:trigger>
            <.dropdown_item phx-click="do" phx-value-what="One">One</.dropdown_item>
            <.dropdown_item phx-click="do" phx-value-what="Two">Another one</.dropdown_item>
          </.dropdown_menu>
        </div>
      </.component_demo>
    </Layouts.docs>
    """
  end

  # A toast, as the menus are far apart on the page
  def handle_event("do", %{"what" => what}, socket) do
    Toast.send(:info, "You chose: #{what}")
    {:noreply, socket}
  end

  def handle_event("sort", %{"by" => sort}, socket), do: {:noreply, assign(socket, sort: sort)}

  defp account_code do
    """
    <.dropdown_menu id="account-menu" align="end">
      <:trigger>Asha Rao</:trigger>
      <.dropdown_label>asha@example.com</.dropdown_label>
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
    <.dropdown_menu id={"file-\#{@file.id}"} trigger_class="btn-sm-icon-ghost" chevron={false} align="end">
      <:trigger>
        <.icon name="lucide-ellipsis" class="size-4" />
        <span class="sr-only">Actions for {@file.name}</span>
      </:trigger>
      <.dropdown_item phx-click="rename" phx-value-id={@file.id}>Rename</.dropdown_item>
      <.dropdown_item phx-click="delete" phx-value-id={@file.id} variant="destructive" data-confirm="Delete it?">
        Delete
      </.dropdown_item>
    </.dropdown_menu>\
    """
  end

  defp buttons_code do
    """
    <.dropdown_menu id="new-menu" trigger_class="btn">
      <:trigger>New</:trigger>
      <.dropdown_item phx-click="new" phx-value-kind="document">Document</.dropdown_item>
    </.dropdown_menu>

    <div class="flex">
      <.button variant="secondary" class="rounded-e-none" phx-click="save">Save</.button>
      <.dropdown_menu
        id="save-menu"
        trigger_class="btn-icon-secondary rounded-s-none border-s border-background"
        chevron={false}
      >
        ...
      </.dropdown_menu>
    </div>\
    """
  end

  defp choice_code do
    """
    <.dropdown_menu id="sort-menu">
      <:trigger>{@sort}</:trigger>
      <.dropdown_item :for={sort <- @sorts} phx-click="sort" phx-value-by={sort}>
        {sort}
        <.icon :if={sort == @sort} name="lucide-check" class="ml-auto size-4" />
      </.dropdown_item>
    </.dropdown_menu>\
    """
  end

  defp side_code do
    """
    <.dropdown_menu id="menu" side="top" align="center">...</.dropdown_menu>\
    """
  end
end
