defmodule SutrauiDemoWeb.Components.RangeSliderLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Range Slider", low: 200, high: 800)}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/range-slider">
      <.docs_header title="Range Slider" description="A lowest and a highest value." />

      <.component_demo title="Price" code={price_code()}>
        <div class="w-full max-w-sm">
          <div class="mb-3 flex justify-between text-sm">
            <span class="font-medium">Price</span>
            <span class="text-muted-foreground tabular-nums">${@low} to ${@high}</span>
          </div>
          <.range_slider
            nonce={@csp_nonce}
            name="price"
            min={0}
            max={1000}
            step={10}
            value_min={@low}
            value_max={@high}
            on_slide="price"
            on_change="price"
          />
        </div>
      </.component_demo>
      <.prose>
        <.inline_code>on_change</.inline_code>
        is pushed when a handle is let go,
        <.inline_code>on_slide</.inline_code>
        while it moves. Both get numbers. Pass the values back, or the next update puts the handles where they were.
      </.prose>

      <.section_heading id="form">In a Form</.section_heading>
      <.prose>
        It posts
        <.inline_code>price_min</.inline_code>
        and
        <.inline_code>price_max</.inline_code>
        with the form, so
        <.inline_code>phx-change</.inline_code>
        on the form is enough.
        <.inline_code>filter[price]</.inline_code>
        posts
        <.inline_code>filter[price_min]</.inline_code>
        and <.inline_code>filter[price_max]</.inline_code>.
      </.prose>

      <.section_heading id="marks">Marks and Values</.section_heading>

      <.component_demo title="Marks" code={marks_code()}>
        <div class="w-full max-w-sm pt-6 pb-4">
          <.range_slider
            nonce={@csp_nonce}
            name="rating"
            min={0}
            max={5}
            step={0.5}
            value_min={2.5}
            value_max={4.5}
            tooltips
            pips
          />
        </div>
      </.component_demo>
      <.prose>
        A mark is always where a handle can stand. Press one to bring the nearest handle.
        <.inline_code>pips</.inline_code>
        also takes <.inline_code>{~s|%{mode: :count, count: 3}|}</.inline_code>,
        <.inline_code>{~s|%{mode: :values, values: [0, 5]}|}</.inline_code>
        or <.inline_code>{~s|%{mode: :steps}|}</.inline_code>.
      </.prose>

      <.component_demo title="Disabled" code={disabled_code()}>
        <.range_slider
          nonce={@csp_nonce}
          name="locked"
          value_min={25}
          value_max={75}
          class="max-w-sm"
          disabled
        />
      </.component_demo>
    </Layouts.docs>
    """
  end

  def handle_event("price", %{"price_min" => low, "price_max" => high}, socket) do
    {:noreply, assign(socket, low: low, high: high)}
  end

  defp price_code do
    """
    <.range_slider
      name="price"
      min={0}
      max={1000}
      step={10}
      value_min={@low}
      value_max={@high}
      on_slide="price"
      on_change="price"
    />

    def handle_event("price", %{"price_min" => low, "price_max" => high}, socket) do
      {:noreply, assign(socket, low: low, high: high)}
    end\
    """
  end

  defp marks_code do
    """
    <.range_slider
      name="rating"
      min={0}
      max={5}
      step={0.5}
      value_min={2.5}
      value_max={4.5}
      tooltips
      pips
    />\
    """
  end

  defp disabled_code do
    """
    <.range_slider name="locked" value_min={25} value_max={75} disabled />\
    """
  end
end
