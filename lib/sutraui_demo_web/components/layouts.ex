defmodule SutrauiDemoWeb.Layouts do
  @moduledoc """
  Layout components for Sutra UI documentation site.
  Refined editorial aesthetic.
  """
  use SutrauiDemoWeb, :html

  embed_templates("layouts/*")

  defp sutra_version, do: to_string(Application.spec(:sutra_ui, :vsn))

  attr(:flash, :map, required: true)
  attr(:current_scope, :map, default: nil)
  attr(:live, :boolean, default: true, doc: "false on pages with no LiveView")
  slot(:inner_block, required: true)

  def app(assigns) do
    ~H"""
    <div class="min-h-screen" style="background: var(--bg); color: var(--fg);">
      <.site_header />
      <main>
        {render_slot(@inner_block)}
      </main>
      <.site_palette />
      <.toast_group flash={@flash} live={@live} />
    </div>
    """
  end

  def search_button(assigns) do
    ~H"""
    <button
      type="button"
      class="search-trigger hidden sm:flex items-center gap-2 px-3 py-1.5 rounded-lg border text-sm transition-colors"
      style="background: var(--bg-subtle); border-color: var(--border); color: var(--fg-muted);"
      phx-click={show_palette("site-palette")}
    >
      <.icon name="lucide-search" class="size-4" />
      <span class="hidden md:inline">Search...</span>
      <kbd
        class="hidden md:inline-flex items-center gap-0.5 px-1.5 py-0.5 rounded text-xs font-mono"
        style="background: var(--bg-muted); color: var(--fg-muted);"
      >
        <span class="text-xs">⌘</span>K
      </kbd>
    </button>
    """
  end

  attr(:flash, :map, required: true)
  attr(:current_scope, :map, default: nil)
  attr(:current_path, :string, default: "/")
  slot(:inner_block, required: true)

  def docs(assigns) do
    ~H"""
    <div class="min-h-screen" style="background: var(--bg); color: var(--fg);">
      <.site_header show_menu_button={true} current_path={@current_path} />

      <div class="mx-auto max-w-6xl px-6">
        <div class="flex gap-16">
          <aside class="hidden lg:block w-56 shrink-0 py-12">
            <div
              id="docs-nav"
              phx-hook="DocsNav"
              class="sticky top-24 max-h-[calc(100vh-6rem)] overflow-y-auto scrollbar-hide"
            >
              <.docs_drawer current_path={@current_path} />
            </div>
          </aside>

          <main class="flex-1 min-w-0 py-12 lg:border-l" style="border-color: var(--border);">
            <article class="max-w-2xl lg:pl-12">
              {render_slot(@inner_block)}
            </article>
          </main>
        </div>
      </div>

      <.mobile_drawer current_path={@current_path} />
      <.site_palette />
      <.toast_group flash={@flash} live />
      <.confirm_host />
      <.form_guard />
    </div>
    """
  end

  attr(:show_menu_button, :boolean, default: false)
  attr(:current_path, :string, default: "/")

  def site_header(assigns) do
    ~H"""
    <header class="site-header sticky top-0 z-50">
      <div class="mx-auto max-w-6xl flex h-16 items-center justify-between px-6">
        <div class="flex items-center gap-4">
          <button
            :if={@show_menu_button}
            type="button"
            class="lg:hidden nav-link -ml-2 p-2"
            aria-label="Open menu"
            phx-click={JS.dispatch("phx:open-mobile-menu")}
          >
            <.icon name="lucide-menu" class="size-5" />
          </button>
          <a href="/" class="site-logo">Sutra UI</a>
          <span class="hidden sm:inline-flex items-center rounded-md border border-border bg-muted/40 px-2 py-0.5 text-xs font-medium text-muted-foreground">
            v{sutra_version()}
          </span>
        </div>

        <nav class="flex items-center gap-6">
          <.link navigate="/docs" class="nav-link hidden sm:block">Documentation</.link>
          <.link navigate="/docs/components" class="nav-link hidden sm:block">
            Components
          </.link>
          <.search_button />
          <.color_theme_picker />
          <.theme_toggle />
          <a
            href="https://github.com/gurujada/sutra_ui"
            target="_blank"
            class="nav-link"
            aria-label="GitHub"
          >
            <.icon name="lucide-github" class="size-5" />
          </a>
        </nav>
      </div>
    </header>
    """
  end

  attr(:current_path, :string, default: "/")

  def mobile_drawer(assigns) do
    ~H"""
    <div
      id="mobile-drawer"
      class="mobile-drawer-overlay fixed inset-0 z-50 hidden lg:hidden"
      phx-hook=".MobileDrawer"
    >
      <div
        class="mobile-drawer-backdrop absolute inset-0 opacity-0 transition-opacity duration-300"
        style="background: rgba(0, 0, 0, 0.5);"
        data-drawer-backdrop
      >
      </div>

      <div
        class="mobile-drawer-panel absolute left-0 top-0 h-full w-72 -translate-x-full transition-transform duration-300"
        style="background: var(--bg); border-right: 1px solid var(--border);"
        data-drawer-panel
      >
        <div
          class="flex h-16 items-center justify-between px-6 border-b"
          style="border-color: var(--border);"
        >
          <div class="flex items-center gap-2">
            <span class="site-logo">Sutra UI</span>
            <span class="inline-flex items-center rounded-md border border-border bg-muted/40 px-2 py-0.5 text-xs font-medium text-muted-foreground">
              v{sutra_version()}
            </span>
          </div>
          <button
            type="button"
            class="nav-link p-2 -mr-2"
            aria-label="Close menu"
            data-drawer-close
          >
            <.icon name="lucide-x" class="size-5" />
          </button>
        </div>

        <div class="px-6 py-8 overflow-y-auto" style="height: calc(100% - 4rem);">
          <.docs_drawer current_path={@current_path} />
        </div>
      </div>
    </div>

    <script :type={Phoenix.LiveView.ColocatedHook} name=".MobileDrawer">
      export default {
        mounted() {
          const container = this.el;
          const backdrop = container.querySelector('[data-drawer-backdrop]');
          const panel = container.querySelector('[data-drawer-panel]');
          const closeBtn = container.querySelector('[data-drawer-close]');
          let isOpen = false;

          const open = () => {
            if (isOpen) return;
            isOpen = true;
            container.classList.remove('hidden');
            container.querySelector('.drawer-link.active')?.scrollIntoView({ block: 'center' });
            // Trigger animation after display change
            requestAnimationFrame(() => {
              backdrop.classList.add('opacity-100');
              backdrop.classList.remove('opacity-0');
              panel.classList.remove('-translate-x-full');
            });
            document.body.style.overflow = 'hidden';
          };

          const close = () => {
            if (!isOpen) return;
            isOpen = false;
            backdrop.classList.remove('opacity-100');
            backdrop.classList.add('opacity-0');
            panel.classList.add('-translate-x-full');
            document.body.style.overflow = '';
            setTimeout(() => {
              container.classList.add('hidden');
            }, 300);
          };

          // Immediate close for navigation (no animation delay)
          const closeImmediate = () => {
            if (!isOpen) return;
            isOpen = false;
            document.body.style.overflow = '';
            container.classList.add('hidden');
            backdrop.classList.remove('opacity-100');
            backdrop.classList.add('opacity-0');
            panel.classList.add('-translate-x-full');
          };

          // Listen for open/close events
          window.addEventListener('phx:open-mobile-menu', open);
          window.addEventListener('phx:close-mobile-menu', closeImmediate);

          // Close handlers
          closeBtn.addEventListener('click', close);
          backdrop.addEventListener('click', close);

          const handleKeydown = (e) => {
            if (e.key === 'Escape' && isOpen) {
              close();
            }
          };
          document.addEventListener('keydown', handleKeydown);

          // Clean up
          this.destroy = () => {
            // Always restore body overflow on destroy
            document.body.style.overflow = '';
            window.removeEventListener('phx:open-mobile-menu', open);
            window.removeEventListener('phx:close-mobile-menu', closeImmediate);
            document.removeEventListener('keydown', handleKeydown);
          };
        },
        destroyed() {
          if (this.destroy) this.destroy();
        }
      }
    </script>
    """
  end

  @themes [
    %{id: "neutral", label: "Neutral", color: "#737373"},
    %{id: "blue", label: "Blue", color: "#3b82f6"},
    %{id: "green", label: "Green", color: "#22c55e"},
    %{id: "rose", label: "Rose", color: "#f43f5e"},
    %{id: "orange", label: "Orange", color: "#f97316"},
    %{id: "violet", label: "Violet", color: "#8b5cf6"}
  ]

  def color_theme_picker(assigns) do
    assigns = assign(assigns, :themes, @themes)

    ~H"""
    <div id="color-theme-picker" phx-hook=".ColorThemePicker" class="relative">
      <button
        type="button"
        class="nav-link flex items-center gap-1.5"
        aria-label="Change color theme"
        aria-haspopup="true"
        data-theme-trigger
      >
        <.icon name="lucide-palette" class="size-4" />
        <.icon name="lucide-chevron-down" class="size-3 opacity-60" />
      </button>

      <div
        class="theme-dropdown absolute right-0 top-full mt-2 p-1.5 rounded-lg border hidden"
        style="background: var(--bg-elevated); border-color: var(--border); min-width: 140px; box-shadow: 0 10px 40px rgba(0,0,0,0.1);"
        data-theme-dropdown
      >
        <div
          class="px-2 py-1.5 text-xs font-medium mb-1"
          style="color: var(--fg-muted); font-family: var(--font-mono);"
        >
          Color Theme
        </div>
        <button
          :for={theme <- @themes}
          type="button"
          class="theme-option w-full flex items-center gap-2.5 px-2 py-1.5 rounded text-sm text-left transition-colors"
          style="color: var(--fg-secondary);"
          data-theme-value={theme.id}
        >
          <span
            class="w-3.5 h-3.5 rounded-full border"
            style={"background: #{theme.color}; border-color: color-mix(in srgb, #{theme.color} 70%, black);"}
          ></span>
          {theme.label}
          <.icon name="lucide-check" class="theme-check ml-auto size-4 hidden" />
        </button>
      </div>
    </div>

    <script :type={Phoenix.LiveView.ColocatedHook} name=".ColorThemePicker">
      export default {
        mounted() {
          const container = this.el;
          const trigger = container.querySelector('[data-theme-trigger]');
          const dropdown = container.querySelector('[data-theme-dropdown]');
          const options = container.querySelectorAll('.theme-option');

          // Update checkmark for current theme
          const updateCheck = () => {
            const current = localStorage.getItem('phx:color-theme') || 'neutral';
            options.forEach(opt => {
              const check = opt.querySelector('.theme-check');
              if (opt.dataset.themeValue === current) {
                check.classList.remove('hidden');
                opt.style.color = 'var(--fg)';
                opt.style.background = 'var(--bg-subtle)';
              } else {
                check.classList.add('hidden');
                opt.style.color = 'var(--fg-secondary)';
                opt.style.background = 'transparent';
              }
            });
          };

          updateCheck();

          // Toggle dropdown
          trigger.addEventListener('click', (e) => {
            e.stopPropagation();
            dropdown.classList.toggle('hidden');
            updateCheck();
          });

          // Select theme
          options.forEach(opt => {
            opt.addEventListener('click', () => {
              const theme = opt.dataset.themeValue;
              window.dispatchEvent(new CustomEvent('phx:set-color-theme', { detail: { theme } }));
              dropdown.classList.add('hidden');
              updateCheck();
            });

            // Hover state
            opt.addEventListener('mouseenter', () => {
              if (!opt.querySelector('.theme-check').classList.contains('hidden')) return;
              opt.style.background = 'var(--bg-subtle)';
            });
            opt.addEventListener('mouseleave', () => {
              if (!opt.querySelector('.theme-check').classList.contains('hidden')) return;
              opt.style.background = 'transparent';
            });
          });

          // Close on outside click
          document.addEventListener('click', (e) => {
            if (!container.contains(e.target)) {
              dropdown.classList.add('hidden');
            }
          });

          // Close on escape
          document.addEventListener('keydown', (e) => {
            if (e.key === 'Escape') {
              dropdown.classList.add('hidden');
            }
          });
        }
      }
    </script>
    """
  end

  def theme_toggle(assigns) do
    ~H"""
    <button
      type="button"
      phx-click={JS.dispatch("phx:toggle-theme")}
      class="nav-link"
      aria-label="Toggle theme"
    >
      <.icon name="lucide-sun" class="size-5 block dark:hidden" />
      <.icon name="lucide-moon" class="size-5 hidden dark:block" />
    </button>
    """
  end

  attr(:current_path, :string, default: "/")

  def docs_drawer(assigns) do
    assigns = assign(assigns, :nav_items, nav_items())

    ~H"""
    <nav class="space-y-10">
      <div :for={section <- @nav_items}>
        <h4 class="drawer-title">{section.group}</h4>
        <div class="space-y-1">
          <.drawer_link
            :for={item <- section.items}
            href={item.href}
            label={item.label}
            marker={item[:marker]}
            external={item[:external] == true}
            current_path={@current_path}
          />
        </div>
      </div>
    </nav>
    """
  end

  attr(:href, :string, required: true)
  attr(:label, :string, required: true)
  attr(:current_path, :string, required: true)
  attr(:marker, :string, default: nil)
  attr(:external, :boolean, default: false)

  # A library of its own, for what is beyond a component.
  defp drawer_link(%{external: true} = assigns) do
    ~H"""
    <a href={@href} target="_blank" rel="noopener" class="drawer-link group/ext">
      {@label}
      <.live_demo_badge class="ml-2" />
    </a>
    """
  end

  defp drawer_link(assigns) do
    active = assigns.current_path == assigns.href
    assigns = assign(assigns, :active, active)

    ~H"""
    <.link
      navigate={@href}
      class={["drawer-link", @active && "active"]}
      phx-click={JS.dispatch("phx:close-mobile-menu")}
    >
      {@label}
      <span
        :if={@marker}
        class="ml-2 rounded-full bg-blue-500/10 px-1.5 py-0.5 text-[10px] font-medium leading-none text-blue-600 dark:text-blue-400"
      >
        {@marker}
      </span>
    </.link>
    """
  end

  attr(:class, :any, default: nil)

  @doc "Beside LiveTable, which has a site of its own with a table to try."
  def live_demo_badge(assigns) do
    ~H"""
    <span class={[
      "inline-flex shrink-0 items-center gap-0.5 rounded-full border border-(--site-accent)/30 bg-(--site-accent)/10 px-1.5 py-0.5 text-[10px] leading-none font-medium text-(--site-accent)",
      @class
    ]}>
      Live demo
    </span>
    """
  end

  attr(:flash, :map, required: true)
  attr(:id, :string, default: "flash-group")

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title={gettext("We can't find the internet")}
        phx-disconnected={show(".phx-client-error #client-error") |> JS.remove_attribute("hidden")}
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="lucide-loader-circle" class="ml-1 size-3 inline animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title={gettext("Something went wrong!")}
        phx-disconnected={show(".phx-server-error #server-error") |> JS.remove_attribute("hidden")}
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="lucide-loader-circle" class="ml-1 size-3 inline animate-spin" />
      </.flash>
    </div>
    """
  end

  @nav_items [
    %{
      group: "Getting Started",
      items: [
        %{
          label: "Introduction",
          icon: "lucide-book-open",
          href: "/docs",
          keywords: ["intro", "overview", "about", "start"]
        },
        %{
          label: "Installation",
          icon: "lucide-download",
          href: "/docs/installation",
          keywords: ["setup", "install", "config", "getting started"]
        },
        %{
          label: "Theming",
          icon: "lucide-palette",
          href: "/docs/theming",
          keywords: ["theme", "colors", "dark mode", "light mode", "customize"]
        }
      ]
    },
    %{
      group: "Form Inputs",
      items: [
        %{
          label: "Checkbox",
          icon: "lucide-square-check",
          href: "/docs/components/checkbox",
          keywords: ["check", "tick", "toggle", "boolean"]
        },
        %{
          label: "Input",
          icon: "lucide-text-cursor-input",
          href: "/docs/components/input",
          keywords: ["text", "field", "form", "textbox"]
        },
        %{
          label: "Date Picker",
          icon: "lucide-calendar-days",
          href: "/docs/components/date-picker",
          keywords: ["date", "time", "range", "datetime", "calendar", "picker"],
          marker: "New"
        },
        %{
          label: "Input OTP",
          icon: "lucide-rectangle-ellipsis",
          href: "/docs/components/input-otp",
          keywords: ["otp", "pin", "mfa", "verification", "code"]
        },
        %{
          label: "File Upload",
          icon: "lucide-upload",
          href: "/docs/components/file-upload",
          keywords: ["upload", "file", "dropzone", "phoenix", "allow_upload"]
        },
        %{
          label: "Input Group",
          icon: "lucide-group",
          href: "/docs/components/input-group",
          keywords: ["prefix", "suffix", "addon", "icon"]
        },
        %{
          label: "Form Guard",
          icon: "lucide-shield-check",
          href: "/docs/components/form-guard",
          keywords: ["unsaved", "error", "leave", "focus"],
          marker: "New"
        },
        %{
          label: "Label",
          icon: "lucide-tag",
          href: "/docs/components/label",
          keywords: ["form", "input", "text", "accessibility"]
        },
        %{
          label: "Live Select",
          icon: "lucide-list-filter",
          href: "/docs/components/live-select",
          keywords: ["search", "autocomplete", "tags", "multi-select", "combobox"]
        },
        %{
          label: "Radio Group",
          icon: "lucide-circle-dot",
          href: "/docs/components/radio-group",
          keywords: ["radio", "option", "choice", "single"]
        },
        %{
          label: "Range Slider",
          icon: "lucide-sliders-horizontal",
          href: "/docs/components/range-slider",
          keywords: ["range", "dual", "min", "max", "filter"]
        },
        %{
          label: "Rows For",
          icon: "lucide-list-plus",
          href: "/docs/components/rows-for",
          keywords: ["inputs_for", "nested", "repeat", "sort", "lines"],
          marker: "New"
        },
        %{
          label: "Select",
          icon: "lucide-chevrons-up-down",
          href: "/docs/components/select",
          keywords: ["dropdown", "picker", "choice", "option"]
        },
        %{
          label: "Slider",
          icon: "lucide-settings-2",
          href: "/docs/components/slider",
          keywords: ["range", "value", "number", "adjust"]
        },
        %{
          label: "Switch",
          icon: "lucide-toggle-right",
          href: "/docs/components/switch",
          keywords: ["toggle", "on", "off", "boolean"]
        },
        %{
          label: "Textarea",
          icon: "lucide-text-align-start",
          href: "/docs/components/textarea",
          keywords: ["text", "multiline", "paragraph", "long"]
        }
      ]
    },
    %{
      group: "Buttons & Actions",
      items: [
        %{
          label: "Button",
          icon: "lucide-mouse-pointer-click",
          href: "/docs/components/button",
          keywords: ["btn", "click", "action", "submit"]
        },
        %{
          label: "Context Menu",
          icon: "lucide-square-mouse-pointer",
          href: "/docs/components/context-menu",
          keywords: ["right click", "context", "menu", "actions"]
        },
        %{
          label: "Dropdown Menu",
          icon: "lucide-square-chevron-down",
          href: "/docs/components/dropdown-menu",
          keywords: ["menu", "context", "actions", "popover"]
        }
      ]
    },
    %{
      group: "Layout",
      items: [
        %{
          label: "Accordion",
          icon: "lucide-list-collapse",
          href: "/docs/components/accordion",
          keywords: ["collapse", "expand", "faq", "sections", "disclosure"]
        },
        %{
          label: "Card",
          icon: "lucide-credit-card",
          href: "/docs/components/card",
          keywords: ["container", "box", "panel"]
        },
        %{
          label: "Header",
          icon: "lucide-heading",
          href: "/docs/components/header",
          keywords: ["page", "title", "subtitle", "actions"]
        },
        %{
          label: "Stepper",
          icon: "lucide-list-ordered",
          href: "/docs/components/stepper",
          keywords: ["steps", "wizard", "form", "checkout", "onboarding"]
        },
        %{
          label: "Tabs",
          icon: "lucide-folder",
          href: "/docs/components/tabs",
          keywords: ["tab", "panel", "switch", "navigation"]
        },
        %{
          label: "Tree View",
          icon: "lucide-folder-tree",
          href: "/docs/components/tree-view",
          keywords: ["tree", "files", "hierarchy", "nested", "folders"]
        }
      ]
    },
    %{
      group: "Navigation",
      items: [
        %{
          label: "Breadcrumb",
          icon: "lucide-chevrons-right",
          href: "/docs/components/breadcrumb",
          keywords: ["navigation", "path", "hierarchy", "trail", "links"]
        },
        %{
          label: "Pagination",
          icon: "lucide-arrow-left-right",
          href: "/docs/components/pagination",
          keywords: ["pages", "page", "next", "previous", "navigation"]
        },
        %{
          label: "Drawer",
          icon: "lucide-panel-left",
          href: "/docs/components/drawer",
          keywords: ["navigation", "menu", "drawer", "panel", "collapsible"]
        },
        %{
          label: "Tab Nav",
          icon: "lucide-panels-top-left",
          href: "/docs/components/tab-nav",
          keywords: [
            "tabs",
            "navigation",
            "routed",
            "server-side",
            "pills",
            "responsive",
            "mobile"
          ]
        }
      ]
    },
    %{
      group: "Feedback",
      items: [
        %{
          label: "Alert",
          icon: "lucide-triangle-alert",
          href: "/docs/components/alert",
          keywords: ["warning", "error", "info", "message", "banner"]
        },
        %{
          label: "Async",
          icon: "lucide-refresh-cw",
          href: "/docs/components/async",
          keywords: ["assign_async", "loading", "retry", "failed"],
          marker: "New"
        },
        %{
          label: "Empty",
          icon: "lucide-inbox",
          href: "/docs/components/empty",
          keywords: ["empty state", "placeholder", "no data", "blank"]
        },
        %{
          label: "Flash",
          icon: "lucide-zap",
          href: "/docs/components/flash",
          keywords: ["notification", "message", "alert", "feedback"]
        },
        %{
          label: "Loading State",
          icon: "lucide-hourglass",
          href: "/docs/components/loading-state",
          keywords: ["loading", "spinner", "wait", "fetch"]
        },
        %{
          label: "Progress",
          icon: "lucide-chart-no-axes-gantt",
          href: "/docs/components/progress",
          keywords: ["progress bar", "loading", "percentage", "completion"]
        },
        %{
          label: "Skeleton",
          icon: "lucide-rows-3",
          href: "/docs/components/skeleton",
          keywords: ["loading", "placeholder", "shimmer", "content loader"]
        },
        %{
          label: "Spinner",
          icon: "lucide-loader",
          href: "/docs/components/spinner",
          keywords: ["loading", "loader", "spin", "waiting"]
        },
        %{
          label: "Toast",
          icon: "lucide-bell",
          href: "/docs/components/toast",
          keywords: ["notification", "message", "alert", "snackbar"]
        }
      ]
    },
    %{
      group: "Overlays",
      items: [
        %{
          label: "Command Menu",
          icon: "lucide-square-terminal",
          href: "/docs/components/command",
          keywords: ["command", "menu", "search", "filter", "list", "keyboard"]
        },
        %{
          label: "Command Palette",
          icon: "lucide-command",
          href: "/docs/components/command-palette",
          keywords: ["palette", "cmdk", "spotlight", "shortcut", "search", "actions"],
          marker: "New 🔥"
        },
        %{
          label: "Confirm",
          icon: "lucide-circle-question-mark",
          href: "/docs/components/confirm",
          keywords: ["confirm", "delete", "danger", "alert", "are you sure"],
          marker: "New"
        },
        %{
          label: "Dialog",
          icon: "lucide-app-window",
          href: "/docs/components/dialog",
          keywords: ["modal", "popup", "overlay", "alert"]
        },
        %{
          label: "Hover Card",
          icon: "lucide-id-card",
          href: "/docs/components/hover-card",
          keywords: ["hover", "preview", "card", "tooltip"]
        },
        %{
          label: "Popover",
          icon: "lucide-message-square",
          href: "/docs/components/popover",
          keywords: ["popup", "dropdown", "floating", "overlay"]
        },
        %{
          label: "Tooltip",
          icon: "lucide-info",
          href: "/docs/components/tooltip",
          keywords: ["hint", "hover", "info", "help"]
        }
      ]
    },
    %{
      group: "Data Display",
      items: [
        %{
          label: "Avatar",
          icon: "lucide-circle-user",
          href: "/docs/components/avatar",
          keywords: ["user", "profile", "image", "initials", "picture"]
        },
        %{
          label: "Badge",
          icon: "lucide-badge-check",
          href: "/docs/components/badge",
          keywords: ["tag", "label", "status", "indicator"]
        },
        %{
          label: "Carousel",
          icon: "lucide-gallery-horizontal",
          href: "/docs/components/carousel",
          keywords: ["slider", "slideshow", "gallery", "scroll", "snap"]
        },
        %{
          label: "Calendar",
          icon: "lucide-calendar",
          href: "/docs/components/calendar",
          keywords: ["calendar", "date", "month", "day"]
        },
        %{
          label: "Marquee",
          icon: "lucide-move-horizontal",
          href: "/docs/components/marquee",
          keywords: [
            "marquee",
            "scroll",
            "ticker",
            "animation",
            "banner",
            "announcement",
            "logos"
          ]
        },
        %{
          label: "Item",
          icon: "lucide-list",
          href: "/docs/components/item",
          keywords: ["list", "row", "card", "leading", "trailing"]
        },
        %{
          label: "Sortable",
          icon: "lucide-arrow-down-up",
          href: "/docs/components/sortable",
          keywords: ["drag", "drop", "reorder", "order", "sort", "move", "cards"],
          marker: "New 🔥"
        },
        %{
          label: "Table",
          icon: "lucide-table",
          href: "/docs/components/table",
          keywords: ["data", "grid", "list", "rows"]
        },
        %{
          label: "LiveTable",
          icon: "lucide-table-properties",
          href: "https://livetable.gurujada.com",
          keywords: ["table", "sort", "filter", "search", "paginate", "export", "csv"],
          external: true
        },
        %{
          label: "Timeline",
          icon: "lucide-history",
          href: "/docs/components/timeline",
          keywords: ["timeline", "activity", "events", "history"]
        }
      ]
    },
    %{
      group: "Chat and AI",
      items: [
        %{
          label: "Chat",
          icon: "lucide-messages-square",
          href: "/docs/components/chat",
          keywords: ["ai", "message", "conversation", "composer"],
          marker: "New 🔥"
        },
        %{
          label: "Response",
          icon: "lucide-sparkles",
          href: "/docs/components/response",
          keywords: ["ai", "markdown", "streaming", "response", "assistant"]
        },
        %{
          label: "Activity",
          icon: "lucide-activity",
          href: "/docs/components/activity",
          keywords: ["ai", "activity", "agent", "progress", "status"]
        }
      ]
    },
    %{
      group: "Utilities",
      items: [
        %{
          label: "Kbd",
          icon: "lucide-keyboard",
          href: "/docs/components/kbd",
          keywords: ["keyboard", "shortcut", "key", "hotkey", "keybinding"]
        },
        %{
          label: "Separator",
          icon: "lucide-minus",
          href: "/docs/components/separator",
          keywords: ["divider", "hr", "line", "separator", "split"]
        },
        %{
          label: "Time",
          icon: "lucide-clock",
          href: "/docs/components/time",
          keywords: ["relative", "local", "ago", "timezone", "date", "clock"],
          marker: "New"
        },
        %{
          label: "Theme Switcher",
          icon: "lucide-sun-moon",
          href: "/docs/components/theme-switcher",
          keywords: ["theme", "dark", "light", "toggle", "mode"]
        }
      ]
    }
  ]

  def nav_items, do: @nav_items

  @doc "The site-wide Cmd+K palette: every docs page, grouped as in the drawer."
  def site_palette(assigns) do
    assigns = assign(assigns, :actions, palette_actions())

    ~H"""
    <.command_palette
      id="site-palette"
      actions={@actions}
      label="Search documentation"
      placeholder="Search documentation..."
    />
    """
  end

  defp palette_actions do
    for section <- @nav_items, item <- section.items do
      [
        id: item.href,
        title: item.label,
        icon: item.icon <> " size-4",
        section: section.group,
        keywords: item.keywords
      ] ++
        if(item[:external],
          do: [href: item.href, badge: "Live demo"],
          else: [navigate: item.href]
        )
    end
  end
end
