defmodule SutrauiDemoWeb.Components.CommandPaletteLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Command Palette")}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/command-palette">
      <.docs_header
        title="Command Palette"
        description="The app's Cmd+K: one palette in the layout that reaches every page and action."
      />

      <.component_demo title="This Site's Palette" code={layout_code()}>
        <div class="grid justify-items-center gap-3">
          <.button phx-click={SutraUI.Commands.Palette.show_palette("site-palette")}>
            Search the docs
          </.button>
          <p class="text-sm text-muted-foreground">
            or press
            <.kbd>Ctrl</.kbd>
            <.kbd>K</.kbd>
            (<.kbd>⌘</.kbd>
            <.kbd>K</.kbd>
            on a Mac)
          </p>
        </div>
      </.component_demo>

      <.which_dialog />

      <.section_heading id="actions">Actions</.section_heading>
      <.prose>
        Actions come from one module, read for each person, so nobody sees what they may not do.
        An action goes to a page, pushes an event, copies text or runs on the server. Its
        <.inline_code>icon</.inline_code>
        is a class, of whichever icons your app has.
      </.prose>
      <.code_block language="elixir" code={actions_code()} />

      <.section_heading id="search">Server Search</.section_heading>
      <.prose>
        Name a source and answer its searches. Results show under their own heading, and an older
        answer never covers a newer one.
      </.prose>
      <.code_block language="elixir" code={search_code()} />
    </Layouts.docs>
    """
  end

  defp layout_code do
    """
    <%!-- once, in the layout --%>
    <.command_palette id="command-palette" commands={@sutra_commands} />

    <.button phx-click={show_palette("command-palette")}>Search</.button>\
    """
  end

  defp actions_code do
    """
    defmodule MyAppWeb.Commands do
      use SutraUI.Commands
      use MyAppWeb, :verified_routes
      alias SutraUI.Commands.Action

      @impl true
      def actions(_socket) do
        [
          Action.new(
            id: "home",
            title: "Go home",
            icon: "lucide-house size-4",
            section: "Go to",
            shortcut: "g h",
            navigate: "/"
          ),
          Action.new(
            id: "invite",
            title: "Invite someone",
            icon: "lucide-user-plus size-4",
            section: "Team",
            event: "invite"
          )
        ]
      end
    end

    # router
    live_session :app, on_mount: [{SutraUI.Commands.Live, MyAppWeb.Commands}] do
      # ...
    end\
    """
  end

  defp search_code do
    """
    @impl true
    def sources, do: [projects: "Projects"]

    @impl true
    def search(:projects, query, socket) do
      for p <- Projects.search(socket.assigns.current_scope, query) do
        Action.new(id: "project:\#{p.id}", title: p.name, navigate: ~p"/projects/\#{p}")
      end
    end\
    """
  end
end
