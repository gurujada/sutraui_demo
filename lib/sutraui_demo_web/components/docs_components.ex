defmodule SutrauiDemoWeb.DocsComponents do
  @moduledoc """
  Documentation components - clean and functional.
  """
  use Phoenix.Component

  attr :title, :string, required: true
  attr :description, :string, default: nil

  def docs_header(assigns) do
    ~H"""
    <header class="mb-10">
      <h1 class="page-title">{@title}</h1>
      <p :if={@description} class="page-description mt-3">{@description}</p>
    </header>
    """
  end

  attr :id, :string, default: nil
  slot :inner_block, required: true

  def section_heading(assigns) do
    ~H"""
    <h2
      id={@id}
      class="text-lg font-semibold mt-12 mb-4 scroll-mt-20"
      style="letter-spacing: -0.01em;"
    >
      {render_slot(@inner_block)}
    </h2>
    """
  end

  attr :id, :string, default: nil
  slot :inner_block, required: true

  def subsection_heading(assigns) do
    ~H"""
    <h3 id={@id} class="text-base font-medium mt-8 mb-3 scroll-mt-20">
      {render_slot(@inner_block)}
    </h3>
    """
  end

  attr :code, :string, required: true
  attr :title, :string, default: nil
  attr :language, :string, default: "heex"
  attr :class, :string, default: nil
  slot :inner_block, required: true

  def component_demo(assigns) do
    ~H"""
    <div class={["demo-container my-6", @class]}>
      <div id={"demo-#{System.unique_integer([:positive])}"} phx-hook=".DemoTabs">
        <div class="demo-tabs">
          <span class="demo-title">{@title}</span>
          <button type="button" class="demo-tab active" data-tab="preview">Preview</button>
          <button type="button" class="demo-tab" data-tab="code">Code</button>
          <button type="button" class="demo-copy-btn" aria-label="Copy code">
            <span class="copy-text">Copy</span>
            <span class="check-text hidden" style="color: var(--site-accent);">Copied</span>
          </button>
        </div>

        <div class="demo-panel demo-preview">
          {render_slot(@inner_block)}
        </div>

        <div class="demo-panel demo-code hidden">
          <.code_block code={@code} language={@language} />
        </div>
      </div>
    </div>

    <script :type={Phoenix.LiveView.ColocatedHook} name=".DemoTabs">
      export default {
        mounted() {
          const container = this.el;
          const tabs = container.querySelectorAll('.demo-tab');
          const previewPanel = container.querySelector('.demo-preview');
          const codePanel = container.querySelector('.demo-code');
          const copyBtn = container.querySelector('.demo-copy-btn');
          const copyText = copyBtn?.querySelector('.copy-text');
          const checkText = copyBtn?.querySelector('.check-text');

          tabs.forEach(tab => {
            tab.addEventListener('click', () => {
              tabs.forEach(t => t.classList.remove('active'));
              tab.classList.add('active');

              if (tab.dataset.tab === 'preview') {
                previewPanel.classList.remove('hidden');
                codePanel.classList.add('hidden');
              } else {
                previewPanel.classList.add('hidden');
                codePanel.classList.remove('hidden');
              }
            });
          });

          if (copyBtn) {
            copyBtn.addEventListener('click', async () => {
              const codeEl = codePanel.querySelector('code');
              if (codeEl) {
                await navigator.clipboard.writeText(codeEl.textContent);
                copyText.classList.add('hidden');
                checkText.classList.remove('hidden');

                // Trigger toast notification
                this.pushEvent("show_toast", {
                  title: "Copied to clipboard"
                });

                setTimeout(() => {
                  copyText.classList.remove('hidden');
                  checkText.classList.add('hidden');
                }, 2000);
              }
            });
          }
        }
      }
    </script>
    """
  end

  attr :code, :string, required: true
  attr :language, :string, default: "elixir"
  attr :filename, :string, default: nil

  def code_block(assigns) do
    highlighted =
      case assigns.language do
        "elixir" -> Makeup.highlight(assigns.code, lexer: Makeup.Lexers.ElixirLexer)
        "heex" -> highlight_heex(assigns.code)
        "html" -> Makeup.highlight(assigns.code, lexer: Makeup.Lexers.HTMLLexer)
        _ -> Plug.HTML.html_escape(assigns.code)
      end

    assigns = assign(assigns, :highlighted, highlighted)

    ~H"""
    <div class="code-block my-4">
      <div :if={@filename} class="code-header">
        <span class="code-filename">{@filename}</span>
      </div>
      <div class="code-body">
        <pre><code>{Phoenix.HTML.raw(@highlighted)}</code></pre>
      </div>
    </div>
    """
  end

  # The Elixir lexer takes a capitalised word between two tags for a module.
  defp highlight_heex(code) do
    code
    |> Makeup.highlight(lexer: Makeup.Lexers.ElixirLexer)
    |> String.replace(~r{<span class="nc">([A-Z][A-Za-z]*)</span>}, "\\1")
  end

  slot :inner_block, required: true

  def inline_code(assigns) do
    ~H"""
    <code class="inline-code">{trimmed(@inner_block)}</code>
    """
  end

  # The slot's text without the line breaks the formatter puts around it, which showed as a gap
  # inside the pill.
  defp trimmed(slot) do
    assigns = %{slot: slot}

    ~H"{render_slot(@slot)}"
    |> Phoenix.HTML.Safe.to_iodata()
    |> IO.iodata_to_binary()
    |> String.trim()
    |> Phoenix.HTML.raw()
  end

  attr :navigate, :string, required: true
  attr :label, :string, required: true

  @doc "A link in running text: one tag, so no stray space before the punctuation after it."
  def text_link(assigns) do
    ~H"""
    <.link
      navigate={@navigate}
      class="text-foreground underline decoration-(--fg-muted) underline-offset-4 hover:decoration-current"
    >{@label}</.link>
    """
  end

  slot :inner_block, required: true

  def prose(assigns) do
    ~H"""
    <p class="leading-7 [&:not(:first-child)]:mt-4" style="color: var(--fg-muted);">
      {render_slot(@inner_block)}
    </p>
    """
  end

  attr :variant, :string, default: "info"
  slot :inner_block, required: true

  def callout(assigns) do
    ~H"""
    <div
      class="my-4 p-4 rounded-lg text-sm leading-relaxed"
      style="background: var(--bg-subtle); border: 1px solid var(--border);"
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  slot :inner_block, required: true

  def list(assigns) do
    ~H"""
    <ul class="my-4 ml-5 list-disc space-y-1" style="color: var(--fg-muted);">
      {render_slot(@inner_block)}
    </ul>
    """
  end

  slot :inner_block, required: true

  def list_item(assigns) do
    ~H"""
    <li class="leading-7">{render_slot(@inner_block)}</li>
    """
  end

  attr :number, :integer, required: true
  attr :title, :string, required: true
  slot :inner_block, required: true

  def step(assigns) do
    ~H"""
    <div class="relative pl-10 pb-8 last:pb-0">
      <div
        class="absolute left-0 flex h-6 w-6 items-center justify-center rounded-full text-xs font-medium"
        style="background: var(--fg); color: var(--bg);"
      >
        {@number}
      </div>
      <div>
        <h3 class="font-medium mb-2">{@title}</h3>
        <div style="color: var(--fg-muted);">
          {render_slot(@inner_block)}
        </div>
      </div>
    </div>
    """
  end

  attr :title, :string, required: true
  attr :description, :string, required: true
  slot :icon, required: true

  def feature_card(assigns) do
    ~H"""
    <div class="feature-card">
      <div class="feature-icon">{render_slot(@icon)}</div>
      <h3 class="feature-title">{@title}</h3>
      <p class="feature-description">{@description}</p>
    </div>
    """
  end

  slot :inner_block, required: true

  def props_table(assigns) do
    ~H"""
    <div class="my-4 border rounded-lg overflow-hidden" style="border-color: var(--border);">
      <table class="w-full text-sm">
        <thead>
          <tr style="background: var(--bg-subtle); border-bottom: 1px solid var(--border);">
            <th class="px-4 py-2 text-left font-medium" style="color: var(--fg);">Prop</th>
            <th class="px-4 py-2 text-left font-medium" style="color: var(--fg);">Type</th>
            <th class="px-4 py-2 text-left font-medium" style="color: var(--fg);">Default</th>
            <th class="px-4 py-2 text-left font-medium" style="color: var(--fg);">Description</th>
          </tr>
        </thead>
        <tbody>
          {render_slot(@inner_block)}
        </tbody>
      </table>
    </div>
    """
  end

  attr :name, :string, required: true
  attr :type, :string, required: true
  attr :default, :string, default: "-"
  attr :required, :boolean, default: false
  slot :inner_block, required: true

  def prop(assigns) do
    ~H"""
    <tr style="border-bottom: 1px solid var(--border);">
      <td class="px-4 py-2">
        <code
          class="px-1.5 py-0.5 rounded text-xs"
          style="background: var(--bg-muted); font-family: var(--font-mono);"
        >
          {@name}
        </code>
        <span :if={@required} class="ml-1 text-xs" style="color: var(--destructive);">*</span>
      </td>
      <td class="px-4 py-2" style="color: var(--fg-muted);">
        <code class="text-xs" style="font-family: var(--font-mono);">{@type}</code>
      </td>
      <td class="px-4 py-2" style="color: var(--fg-muted);">
        <code class="text-xs" style="font-family: var(--font-mono);">{@default}</code>
      </td>
      <td class="px-4 py-2" style="color: var(--fg-muted);">
        {render_slot(@inner_block)}
      </td>
    </tr>
    """
  end

  attr :demo, :atom, required: true
  attr :class, :string, default: nil
  slot :inner_block, required: true

  @doc "An animated example that plays when it is on screen (see `DemoPlayer`), with Replay."
  def play_in_view(assigns) do
    ~H"""
    <div
      id={"play-#{@demo}"}
      phx-hook=".PlayInView"
      data-demo={@demo}
      class={["grid w-full gap-4", @class]}
    >
      {render_slot(@inner_block)}
      <SutraUI.Button.button
        size="sm"
        variant="ghost"
        class="-ml-2.5 justify-self-start text-muted-foreground"
        phx-click="replay_demo"
        phx-value-demo={@demo}
      >
        <span class="lucide-rotate-ccw size-3.5" aria-hidden="true"></span> Replay
      </SutraUI.Button.button>
    </div>

    <script :type={Phoenix.LiveView.ColocatedHook} name=".PlayInView">
      export default {
        mounted() {
          this.inView = false
          this.observer = new IntersectionObserver(([entry]) => {
            // Most of it on screen, or as much as fits: then it plays. Gone completely: it stops.
            const enough = entry.intersectionRatio >= 0.6 || entry.intersectionRect.height >= window.innerHeight * 0.6
            if (!this.inView && enough) {
              this.inView = true
              this.pushEvent("play_demo", {demo: this.el.dataset.demo})
            } else if (this.inView && !entry.isIntersecting) {
              this.inView = false
              this.pushEvent("leave_demo", {demo: this.el.dataset.demo})
            }
          }, {threshold: [0, 0.2, 0.4, 0.6, 0.8, 1]})
          this.observer.observe(this.el)
        },
        reconnected() {
          if (this.inView) this.pushEvent("play_demo", {demo: this.el.dataset.demo})
        },
        destroyed() {
          this.observer.disconnect()
        }
      }
    </script>
    """
  end

  @doc "Which of the dialogs to use, for the pages of all four."
  def which_dialog(assigns) do
    ~H"""
    <.section_heading id="which">Which One?</.section_heading>
    <SutraUI.Table.table>
      <thead>
        <tr>
          <th>To</th>
          <th>Use</th>
        </tr>
      </thead>
      <tbody>
        <tr>
          <td class="whitespace-normal">Show a form, details or any other content</td>
          <td class="whitespace-normal">
            <.text_link navigate="/docs/components/dialog" label="Dialog" />
          </td>
        </tr>
        <tr>
          <td class="whitespace-normal">Ask before something that cannot be undone</td>
          <td class="whitespace-normal">
            <.text_link navigate="/docs/components/confirm" label="Confirm" />
          </td>
        </tr>
        <tr>
          <td class="whitespace-normal">Pick one of many things, in one place</td>
          <td class="whitespace-normal">
            <.text_link navigate="/docs/components/command" label="Command Dialog" />, a dialog
            with a search list already in it
          </td>
        </tr>
        <tr>
          <td class="whitespace-normal">Go anywhere or do anything, from any page, with Ctrl+K</td>
          <td class="whitespace-normal">
            <.text_link navigate="/docs/components/command-palette" label="Command Palette" />
          </td>
        </tr>
      </tbody>
    </SutraUI.Table.table>
    """
  end
end
