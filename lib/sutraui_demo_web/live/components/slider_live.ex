defmodule SutrauiDemoWeb.Components.SliderLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Slider", volume: 50)}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/slider">
      <.docs_header
        title="Slider"
        description="One number out of a range, when about right is right enough."
      />

      <.component_demo title="In a Form" code={form_code()}>
        <form id="volume-form" phx-change="volume" class="w-full max-w-sm">
          <div class="mb-2 flex justify-between text-sm">
            <label for="volume" class="font-medium">Volume</label>
            <span class="text-muted-foreground tabular-nums">
              <output for="volume">{@volume}</output>%
            </span>
          </div>
          <.slider nonce={@csp_nonce} id="volume" name="volume" value={@volume} />
        </form>
      </.component_demo>
      <.prose>
        An
        <.inline_code>&lt;output for&gt;</.inline_code>
        follows the slider in the browser. The server hears of it through the form.
        <.inline_code>&lt;.input type=&quot;range&quot;&gt;</.inline_code>
        does the label and errors for you.
      </.prose>

      <.section_heading id="step">Range and Step</.section_heading>
      <.prose>
        A decimal
        <.inline_code>step</.inline_code>
        gives decimal values.
      </.prose>

      <.component_demo title="Decimals" code={step_code()}>
        <div class="w-full max-w-sm">
          <div class="mb-2 flex justify-between text-sm">
            <label for="opacity" class="font-medium">Opacity</label>
            <output for="opacity" class="text-muted-foreground tabular-nums">0.8</output>
          </div>
          <.slider
            nonce={@csp_nonce}
            id="opacity"
            name="opacity"
            min={0}
            max={1}
            step={0.05}
            value={0.8}
          />
        </div>
      </.component_demo>

      <.component_demo title="Disabled" code={disabled_code()}>
        <.slider
          nonce={@csp_nonce}
          id="locked"
          aria-label="Locked"
          value={30}
          class="max-w-sm"
          disabled
        />
      </.component_demo>
    </Layouts.docs>
    """
  end

  def handle_event("volume", %{"volume" => volume}, socket) do
    {:noreply, assign(socket, volume: String.to_integer(volume))}
  end

  defp form_code do
    """
    <form phx-change="volume">
      <label for="volume">Volume</label>
      <output for="volume">{@volume}</output>%
      <.slider id="volume" name="volume" value={@volume} />
    </form>

    def handle_event("volume", %{"volume" => volume}, socket) do
      {:noreply, assign(socket, volume: String.to_integer(volume))}
    end\
    """
  end

  defp step_code do
    """
    <.slider id="opacity" name="opacity" min={0} max={1} step={0.05} value={0.8} />\
    """
  end

  defp disabled_code do
    """
    <.slider id="locked" value={30} disabled />\
    """
  end
end
