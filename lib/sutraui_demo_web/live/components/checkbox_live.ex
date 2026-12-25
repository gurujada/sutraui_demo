defmodule SutrauiDemoWeb.Components.CheckboxLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Checkbox", form: to_form(%{}, as: :account))}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/checkbox">
      <.docs_header title="Checkbox" description="On or off, or some of a few." />

      <.component_demo title="With a Label" code={label_code()}>
        <label class="flex cursor-pointer items-center gap-2 text-sm">
          <.checkbox name="updates" checked /> Email me about new releases
        </label>
      </.component_demo>

      <.section_heading id="form">In a Form</.section_heading>
      <.prose>
        In a form, use <.inline_code>&lt;.input type="checkbox"&gt;</.inline_code>: it posts
        <.inline_code>"false"</.inline_code>
        when unchecked, and adds the label, the help text and the errors.
      </.prose>

      <.component_demo title="Form" code={form_code()}>
        <.form for={@form} id="terms-form" phx-change="validate" class="w-full max-w-sm">
          <.input
            field={@form[:terms]}
            type="checkbox"
            label="I agree to the terms"
            description="You can read them first."
          />
        </.form>
      </.component_demo>

      <.section_heading id="many">Several of One Name</.section_heading>
      <.prose>
        Give each its own
        <.inline_code>value</.inline_code>
        and a name that ends in <.inline_code>[]</.inline_code>. The browser posts the checked ones as a list.
      </.prose>

      <.component_demo title="Several" code={many_code()}>
        <fieldset class="grid gap-2 text-sm">
          <legend class="mb-2 font-medium">Days</legend>
          <label :for={day <- ~w(Mon Tue Wed)} class="flex cursor-pointer items-center gap-2">
            <.checkbox name="days[]" value={day} checked={day == "Tue"} /> {day}
          </label>
        </fieldset>
      </.component_demo>

      <.component_demo title="Disabled" code={disabled_code()}>
        <div class="grid gap-3 text-sm text-muted-foreground">
          <label class="flex items-center gap-2"><.checkbox name="a" disabled /> Off</label>
          <label class="flex items-center gap-2"><.checkbox name="b" checked disabled /> On</label>
        </div>
      </.component_demo>
    </Layouts.docs>
    """
  end

  def handle_event("validate", %{"account" => params}, socket) do
    errors = if params["terms"] == "true", do: [], else: [terms: {"must be accepted", []}]

    {:noreply,
     assign(socket, form: to_form(params, as: :account, errors: errors, action: :validate))}
  end

  defp label_code do
    """
    <label class="flex items-center gap-2 text-sm">
      <.checkbox name="updates" checked /> Email me about new releases
    </label>\
    """
  end

  defp form_code do
    """
    <.input
      field={@form[:terms]}
      type="checkbox"
      label="I agree to the terms"
      description="You can read them first."
    />\
    """
  end

  defp many_code do
    """
    <label :for={day <- @days}>
      <.checkbox name="days[]" value={day} checked={day in @chosen} /> {day}
    </label>\
    """
  end

  defp disabled_code do
    """
    <.checkbox name="a" disabled />
    <.checkbox name="b" checked disabled />\
    """
  end
end
