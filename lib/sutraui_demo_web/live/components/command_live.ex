defmodule SutrauiDemoWeb.Components.CommandLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Command Menu", chosen: nil)}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/command">
      <.docs_header
        title="Command Menu"
        description="A searchable list you write in HEEx, in the page or in a dialog a button opens."
      />

      <.component_demo title="Inline Command" code={inline_code()}>
        <.command
          nonce={@csp_nonce}
          id="demo-command"
          placeholder="Search actions..."
          class="w-full max-w-sm rounded-lg border bg-popover shadow-md"
        >
          <.command_group heading="Suggestions">
            <.command_item phx-click="show_toast" phx-value-title="Calendar" id="calendar">
              <.icon name="lucide-calendar" class="size-4 text-muted-foreground" /> Calendar
            </.command_item>
            <.command_item phx-click="show_toast" phx-value-title="Search Emoji" id="search-emoji">
              <.icon name="lucide-smile" class="size-4 text-muted-foreground" /> Search Emoji
            </.command_item>
            <.command_item phx-click="show_toast" phx-value-title="Calculator" id="calculator">
              <.icon name="lucide-calculator" class="size-4 text-muted-foreground" /> Calculator
            </.command_item>
          </.command_group>
          <.command_separator />
          <.command_group heading="Settings">
            <.command_item
              phx-click="show_toast"
              phx-value-title="Profile"
              id="profile"
              keywords={["account", "user"]}
            >
              <.icon name="lucide-user" class="size-4 text-muted-foreground" /> Profile
            </.command_item>
            <.command_item
              phx-click="show_toast"
              phx-value-title="Settings"
              id="settings"
              keywords={["preferences", "config"]}
            >
              <.icon name="lucide-settings" class="size-4 text-muted-foreground" /> Settings
            </.command_item>
          </.command_group>
        </.command>
      </.component_demo>

      <.section_heading id="command-dialog">Command Dialog</.section_heading>
      <.prose>
        <.inline_code>.command_dialog</.inline_code>
        is the same menu inside a
        <.text_link navigate="/docs/components/dialog" label="Dialog" />, with the search box
        focused when it opens. Close it yourself after a pick.
      </.prose>

      <.component_demo title="Command Dialog" code={dialog_code()}>
        <div class="grid justify-items-center gap-3">
          <.button
            variant="outline"
            phx-click={SutraUI.Command.show_command_dialog("demo-command-dialog")}
          >
            Assign to…
          </.button>
          <p :if={@chosen} class="text-sm text-muted-foreground">Assigned to {@chosen}</p>
        </div>
        <.command_dialog nonce={@csp_nonce} id="demo-command-dialog" placeholder="Search people...">
          <.command_group heading="Team">
            <.command_item
              :for={name <- ["Asha Rao", "Ben Ito", "Carla Diaz"]}
              id={"assign-#{name |> String.downcase() |> String.replace(" ", "-")}"}
              phx-click={
                JS.push("assign", value: %{name: name})
                |> SutraUI.Command.hide_command_dialog("demo-command-dialog")
              }
            >
              <.avatar
                initials={name |> String.split() |> Enum.map_join(&String.first/1)}
                class="size-6 text-[0.625rem]"
              /> {name}
            </.command_item>
          </.command_group>
        </.command_dialog>
      </.component_demo>

      <.section_heading id="keywords">Search Keywords</.section_heading>
      <.prose>
        Other words an item should be found by.
      </.prose>

      <.code_block language="heex" code={keywords_code()} />

      <.which_dialog />
    </Layouts.docs>
    """
  end

  def handle_event("assign", %{"name" => name}, socket) do
    {:noreply, assign(socket, chosen: name)}
  end

  defp inline_code do
    """
    <.command id="actions" placeholder="Search actions...">
      <.command_group heading="Suggestions">
        <.command_item id="calendar">
          <.icon name="lucide-calendar" class="size-4 text-muted-foreground" />
          Calendar
        </.command_item>
        <.command_item id="emoji">
          <.icon name="lucide-smile" class="size-4 text-muted-foreground" />
          Search Emoji
        </.command_item>
      </.command_group>
      <.command_separator />
      <.command_group heading="Settings">
        <.command_item id="profile">
          <.icon name="lucide-user" class="size-4 text-muted-foreground" />
          Profile
        </.command_item>
      </.command_group>
    </.command>\
    """
  end

  defp dialog_code do
    """
    <.button phx-click={show_command_dialog("assign")}>Assign to…</.button>

    <.command_dialog id="assign" placeholder="Search people...">
      <.command_group heading="Team">
        <.command_item
          :for={p <- @people}
          id={p.id}
          phx-click={JS.push("assign", value: %{id: p.id}) |> hide_command_dialog("assign")}
        >
          <.avatar initials={p.initials} class="size-6" />
          {p.name}
        </.command_item>
      </.command_group>
    </.command_dialog>\
    """
  end

  defp keywords_code do
    """
    <.command_item id="settings" keywords={["preferences", "config", "options"]}>
      <.icon name="lucide-settings" class="size-4 text-muted-foreground" />
      Settings
    </.command_item>

    <!-- Now searchable by "settings", "preferences", "config", or "options" -->\
    """
  end
end
