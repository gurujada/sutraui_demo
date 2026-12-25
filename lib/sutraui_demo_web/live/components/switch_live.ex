defmodule SutrauiDemoWeb.Components.SwitchLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok,
     assign(socket,
       page_title: "Switch",
       airplane: false,
       form: to_form(%{"alerts" => "true"}, as: :settings)
     )}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/switch">
      <.docs_header title="Switch" description="A setting that takes effect at once." />

      <.component_demo title="Saved at Once" code={now_code()}>
        <label class="flex w-full max-w-xs cursor-pointer items-center justify-between text-sm">
          <span>
            <span class="block font-medium">Airplane mode</span>
            <span class="text-muted-foreground">{if @airplane, do: "On", else: "Off"}</span>
          </span>
          <.switch name="airplane" checked={@airplane} phx-click="toggle" />
        </label>
      </.component_demo>

      <.section_heading id="form">In a Form</.section_heading>
      <.prose>
        Use <.inline_code>&lt;.input type=&quot;switch&quot;&gt;</.inline_code>. For something people confirm with a Save button, a
        <.text_link navigate="/docs/components/checkbox" label="Checkbox" /> is clearer.
      </.prose>

      <.component_demo title="Form" code={form_code()}>
        <.form for={@form} id="alerts-form" class="w-full max-w-xs">
          <.input field={@form[:alerts]} type="switch" label="Email alerts" />
        </.form>
      </.component_demo>

      <.component_demo title="Disabled" code={disabled_code()}>
        <div class="flex gap-6">
          <.switch name="a" aria-label="Off" disabled />
          <.switch name="b" aria-label="On" checked disabled />
        </div>
      </.component_demo>
    </Layouts.docs>
    """
  end

  def handle_event("toggle", _params, socket) do
    {:noreply, update(socket, :airplane, &(!&1))}
  end

  defp now_code do
    """
    <label>
      Airplane mode
      <.switch name="airplane" checked={@airplane} phx-click="toggle" />
    </label>

    def handle_event("toggle", _params, socket) do
      {:noreply, update(socket, :airplane, &(!&1))}
    end\
    """
  end

  defp form_code do
    """
    <.input field={@form[:alerts]} type="switch" label="Email alerts" />\
    """
  end

  defp disabled_code do
    """
    <.switch name="a" disabled />
    <.switch name="b" checked disabled />\
    """
  end
end
