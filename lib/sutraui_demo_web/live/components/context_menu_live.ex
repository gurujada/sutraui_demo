defmodule SutrauiDemoWeb.Components.ContextMenuLive do
  use SutrauiDemoWeb, :live_view

  alias SutraUI.Toast

  def mount(_params, _session, socket) do
    {:ok,
     assign(socket,
       page_title: "Context Menu",
       auto_save: true,
       view_mode: "list"
     )}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/context-menu">
      <.docs_header
        title="Context Menu"
        description="Displays actions from a right click, long press, or keyboard context-menu command."
      />

      <.component_demo
        title="Basic"
        code={basic_code()}
        class="[&_.demo-preview]:min-h-[300px]"
      >
        <div class="grid w-full gap-4">
          <.context_menu nonce={@csp_nonce} id="message-menu" trigger_class="w-full">
            <:trigger>
              <div class="flex h-40 w-full items-center justify-center rounded-lg border border-dashed border-border text-sm text-muted-foreground">
                Right click here
              </div>
            </:trigger>
            <.context_menu_label>Message</.context_menu_label>
            <.context_menu_item phx-click="do" phx-value-what="Reply">
              <.icon name="lucide-reply" class="size-4 text-muted-foreground" /> Reply
            </.context_menu_item>
            <.context_menu_item phx-click="do" phx-value-what="Copy link">
              <.icon name="lucide-copy" class="size-4 text-muted-foreground" /> Copy link
            </.context_menu_item>
            <.context_menu_separator />
            <.context_menu_item variant="destructive" phx-click="do" phx-value-what="Delete">
              <.icon name="lucide-trash-2" class="size-4" /> Delete
            </.context_menu_item>
          </.context_menu>
        </div>
      </.component_demo>

      <.prose>
        Put
        <.inline_code>phx-click</.inline_code>
        on an item and pass values with <.inline_code>phx-value-*</.inline_code>. Add
        <.inline_code>phx-target</.inline_code>
        when a component handles it.
      </.prose>

      <.section_heading id="shortcuts">With Shortcuts</.section_heading>
      <.prose>
        Display keyboard hints with the
        <.inline_code>shortcut</.inline_code>
        prop on <.inline_code>context_menu_item</.inline_code>.
      </.prose>

      <.component_demo
        title="With Shortcuts"
        code={shortcuts_code()}
        class="[&_.demo-preview]:min-h-[300px]"
      >
        <.context_menu nonce={@csp_nonce} id="editor-menu" trigger_class="w-full">
          <:trigger>
            <div class="flex h-40 w-full items-center justify-center rounded-lg border border-dashed border-border text-sm text-muted-foreground">
              Right click the editor
            </div>
          </:trigger>
          <.context_menu_item shortcut="⌘Z" phx-click="do" phx-value-what="Undo">
            Undo
          </.context_menu_item>
          <.context_menu_item shortcut="⇧⌘Z" phx-click="do" phx-value-what="Redo">
            Redo
          </.context_menu_item>
          <.context_menu_separator />
          <.context_menu_item shortcut="⌘C" phx-click="do" phx-value-what="Copy">
            Copy
          </.context_menu_item>
          <.context_menu_item shortcut="⌘V" phx-click="do" phx-value-what="Paste">
            Paste
          </.context_menu_item>
        </.context_menu>
      </.component_demo>

      <.section_heading id="checkbox-radio">Checkbox And Radio Items</.section_heading>
      <.prose>
        Use
        <.inline_code>context_menu_checkbox_item</.inline_code>
        for toggleable boolean states and
        <.inline_code>context_menu_radio_item</.inline_code>
        for mutually exclusive choices. Both show an indicator when checked.
      </.prose>

      <.component_demo
        title="Checkbox And Radio"
        code={checkbox_radio_code()}
        class="[&_.demo-preview]:min-h-[300px]"
      >
        <.context_menu nonce={@csp_nonce} id="settings-menu" trigger_class="w-full">
          <:trigger>
            <div class="flex h-40 w-full items-center justify-center rounded-lg border border-dashed border-border text-sm text-muted-foreground">
              Right click for settings
            </div>
          </:trigger>
          <.context_menu_label>Preferences</.context_menu_label>
          <.context_menu_checkbox_item checked={@auto_save} phx-click="toggle-autosave">
            Auto-save
          </.context_menu_checkbox_item>
          <.context_menu_separator />
          <.context_menu_label>View</.context_menu_label>
          <.context_menu_radio_item
            value="list"
            checked={@view_mode == "list"}
            phx-click="set-view"
            phx-value-mode="list"
          >
            List view
          </.context_menu_radio_item>
          <.context_menu_radio_item
            value="grid"
            checked={@view_mode == "grid"}
            phx-click="set-view"
            phx-value-mode="grid"
          >
            Grid view
          </.context_menu_radio_item>
          <.context_menu_radio_item
            value="compact"
            checked={@view_mode == "compact"}
            phx-click="set-view"
            phx-value-mode="compact"
          >
            Compact view
          </.context_menu_radio_item>
        </.context_menu>
      </.component_demo>

      <.section_heading id="submenu">With Submenu</.section_heading>
      <.prose>
        Nest
        <.inline_code>context_menu_sub</.inline_code>
        with a
        <.inline_code>:trigger</.inline_code>
        slot and menu items to build submenus. Submenus open on hover (mouse)
        and on Right-arrow (keyboard); Left-arrow or Escape closes them.
      </.prose>

      <.component_demo
        title="With Submenu"
        code={submenu_code()}
        class="[&_.demo-preview]:min-h-[300px]"
      >
        <.context_menu nonce={@csp_nonce} id="share-menu" trigger_class="w-full">
          <:trigger>
            <div class="flex h-40 w-full items-center justify-center rounded-lg border border-dashed border-border text-sm text-muted-foreground">
              Right click to share
            </div>
          </:trigger>
          <.context_menu_item phx-click="do" phx-value-what="Open">
            <.icon name="lucide-external-link" class="size-4 text-muted-foreground" /> Open
          </.context_menu_item>
          <.context_menu_separator />
          <.context_menu_sub>
            <:trigger>Share</:trigger>
            <.context_menu_item phx-click="do" phx-value-what="Copy link">
              Copy link
            </.context_menu_item>
            <.context_menu_item phx-click="do" phx-value-what="Email">Email</.context_menu_item>
            <.context_menu_item phx-click="do" phx-value-what="Twitter">Twitter</.context_menu_item>
          </.context_menu_sub>
        </.context_menu>
      </.component_demo>
    </Layouts.docs>
    """
  end

  def handle_event("toggle-autosave", _params, socket) do
    {:noreply, assign(socket, auto_save: !socket.assigns.auto_save)}
  end

  def handle_event("set-view", %{"mode" => mode}, socket) do
    {:noreply, assign(socket, view_mode: mode)}
  end

  # A toast, as the menus are far apart on the page
  def handle_event("do", %{"what" => what}, socket) do
    Toast.send(:info, "You chose: #{what}")
    {:noreply, socket}
  end

  defp basic_code do
    """
    <.context_menu id="message-menu" trigger_class="w-full">
      <:trigger>
        <div class="flex h-40 w-full items-center justify-center rounded-lg border border-dashed border-border text-sm text-muted-foreground">
          Right click here
        </div>
      </:trigger>
      <.context_menu_label>Message</.context_menu_label>
      <.context_menu_item phx-click="reply">
        <.icon name="lucide-reply" class="size-4 text-muted-foreground" /> Reply
      </.context_menu_item>
      <.context_menu_item phx-click="copy-link" phx-value-id="message-42">
        <.icon name="lucide-copy" class="size-4 text-muted-foreground" /> Copy link
      </.context_menu_item>
      <.context_menu_separator />
      <.context_menu_item variant="destructive" phx-click="delete">
        <.icon name="lucide-trash-2" class="size-4" /> Delete
      </.context_menu_item>
    </.context_menu>\
    """
  end

  defp shortcuts_code do
    """
    <.context_menu id="editor-menu" trigger_class="w-full">
      <:trigger>
        <div class="flex h-40 w-full items-center justify-center rounded-lg border border-dashed border-border text-sm text-muted-foreground">
          Right click the editor
        </div>
      </:trigger>
      <.context_menu_item shortcut="⌘Z">Undo</.context_menu_item>
      <.context_menu_item shortcut="⇧⌘Z">Redo</.context_menu_item>
      <.context_menu_separator />
      <.context_menu_item shortcut="⌘C">Copy</.context_menu_item>
      <.context_menu_item shortcut="⌘V">Paste</.context_menu_item>
    </.context_menu>\
    """
  end

  defp checkbox_radio_code do
    """
    <.context_menu id="settings-menu" trigger_class="w-full">
      <:trigger>
        <div class="flex h-40 w-full items-center justify-center rounded-lg border border-dashed border-border text-sm text-muted-foreground">
          Right click for settings
        </div>
      </:trigger>
      <.context_menu_label>Preferences</.context_menu_label>
      <.context_menu_checkbox_item checked={@auto_save} phx-click="toggle-autosave">
        Auto-save
      </.context_menu_checkbox_item>
      <.context_menu_separator />
      <.context_menu_label>View</.context_menu_label>
      <.context_menu_radio_item value="list" checked={@view_mode == "list"} phx-click="set-view" phx-value-mode="list">
        List view
      </.context_menu_radio_item>
      <.context_menu_radio_item value="grid" checked={@view_mode == "grid"} phx-click="set-view" phx-value-mode="grid">
        Grid view
      </.context_menu_radio_item>
      <.context_menu_radio_item value="compact" checked={@view_mode == "compact"} phx-click="set-view" phx-value-mode="compact">
        Compact view
      </.context_menu_radio_item>
    </.context_menu>\
    """
  end

  defp submenu_code do
    """
    <.context_menu id="share-menu" trigger_class="w-full">
      <:trigger>
        <div class="flex h-40 w-full items-center justify-center rounded-lg border border-dashed border-border text-sm text-muted-foreground">
          Right click to share
        </div>
      </:trigger>
      <.context_menu_item>
        <.icon name="lucide-external-link" class="size-4 text-muted-foreground" /> Open
      </.context_menu_item>
      <.context_menu_separator />
      <.context_menu_sub>
        <:trigger>Share</:trigger>
        <.context_menu_item phx-click="copy-link">Copy link</.context_menu_item>
        <.context_menu_item phx-click="email">Email</.context_menu_item>
        <.context_menu_item phx-click="twitter">Twitter</.context_menu_item>
      </.context_menu_sub>
    </.context_menu>\
    """
  end
end
