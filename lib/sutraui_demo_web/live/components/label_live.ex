defmodule SutrauiDemoWeb.Components.LabelLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Label")}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/label">
      <.docs_header title="Label" description="The name of a control of your own." />
      <.prose>
        <.inline_code>&lt;.input&gt;</.inline_code>
        has its own label. This one is for the rest: a bare
        <.text_link navigate="/docs/components/textarea" label="Textarea" />, a
        <.text_link navigate="/docs/components/slider" label="Slider" />, an input you wrote.
      </.prose>

      <.component_demo title="Label" code={label_code()}>
        <div class="w-full max-w-sm">
          <.label for="search-box">Find an order</.label>
          <input id="search-box" type="search" class="input mt-1.5" placeholder="Order number" />
        </div>
      </.component_demo>
    </Layouts.docs>
    """
  end

  defp label_code do
    """
    <.label for="search-box">Find an order</.label>
    <input id="search-box" type="search" class="input" />\
    """
  end
end
