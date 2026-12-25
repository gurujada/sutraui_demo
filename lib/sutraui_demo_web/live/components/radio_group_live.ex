defmodule SutrauiDemoWeb.Components.RadioGroupLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok,
     assign(socket, page_title: "Radio Group", form: to_form(%{"plan" => "free"}, as: :account))}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/radio-group">
      <.docs_header title="Radio Group" description="One of a few, all in view." />

      <.component_demo title="In a Form" code={form_code()}>
        <.form for={@form} id="plan-form" phx-change="validate">
          <.radio_group field={@form[:plan]} label="Plan" description="Change it whenever you like.">
            <:radio value="free" label="Free">For trying it out</:radio>
            <:radio value="pro" label="Pro">For teams</:radio>
            <:radio value="legacy" label="Legacy" disabled>No longer sold</:radio>
          </.radio_group>
        </.form>
      </.component_demo>

      <.section_heading id="errors">Errors</.section_heading>
      <.prose>
        Errors come from the field. Without one, pass <.inline_code>name</.inline_code>,
        <.inline_code>value</.inline_code>
        and <.inline_code>errors</.inline_code>.
      </.prose>

      <.component_demo title="Errors" code={errors_code()}>
        <.radio_group name="priority" label="Priority" errors={["can't be blank"]} required>
          <:radio value="low" label="Low" />
          <:radio value="high" label="High" />
        </.radio_group>
      </.component_demo>

      <.section_heading id="layout">Your Own Layout</.section_heading>
      <.prose>
        <.inline_code>&lt;.radio&gt;</.inline_code>
        is one radio. Radios with the same
        <.inline_code>name</.inline_code>
        belong together.
      </.prose>

      <.component_demo title="One Row" code={radio_code()}>
        <div class="flex gap-6">
          <.radio
            :for={size <- ~w(S M L)}
            name="size"
            value={size}
            label={size}
            checked={size == "M"}
          />
        </div>
      </.component_demo>
    </Layouts.docs>
    """
  end

  def handle_event("validate", %{"account" => params}, socket) do
    {:noreply, assign(socket, form: to_form(params, as: :account))}
  end

  defp form_code do
    """
    <.radio_group field={@form[:plan]} label="Plan" description="Change it whenever you like.">
      <:radio value="free" label="Free">For trying it out</:radio>
      <:radio value="pro" label="Pro">For teams</:radio>
      <:radio value="legacy" label="Legacy" disabled>No longer sold</:radio>
    </.radio_group>\
    """
  end

  defp errors_code do
    """
    <.radio_group name="priority" label="Priority" errors={["can't be blank"]} required>
      <:radio value="low" label="Low" />
      <:radio value="high" label="High" />
    </.radio_group>\
    """
  end

  defp radio_code do
    """
    <div class="flex gap-6">
      <.radio :for={size <- ~w(S M L)} name="size" value={size} label={size} />
    </div>\
    """
  end
end
