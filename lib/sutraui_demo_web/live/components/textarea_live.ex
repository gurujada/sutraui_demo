defmodule SutrauiDemoWeb.Components.TextareaLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Textarea", form: to_form(%{}, as: :post))}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/textarea">
      <.docs_header title="Textarea" description="More than one line of text." />

      <.component_demo title="In a Form" code={form_code()}>
        <.form for={@form} id="note-form" phx-change="validate" class="w-full max-w-sm">
          <.input
            field={@form[:note]}
            type="textarea"
            label="Note"
            description="At most 40 characters."
            rows="4"
          />
        </.form>
      </.component_demo>

      <.section_heading id="alone">On Its Own</.section_heading>
      <.prose>
        <.inline_code>&lt;.textarea&gt;</.inline_code>
        is the bare control, for layouts of your own. With
        <.inline_code>field</.inline_code>
        it takes the id, name, value and error state; the label and the messages are yours.
      </.prose>

      <.component_demo title="Bare" code={bare_code()}>
        <div class="grid w-full max-w-sm gap-1.5">
          <.label for="reply">Reply</.label>
          <.textarea id="reply" name="reply" rows={2} placeholder="Write a reply" />
        </div>
      </.component_demo>

      <.component_demo title="Disabled" code={disabled_code()}>
        <.textarea aria-label="Reply" class="max-w-sm" value="Replies are closed." disabled />
      </.component_demo>
    </Layouts.docs>
    """
  end

  def handle_event("validate", %{"post" => %{"note" => note} = params}, socket) do
    errors = if String.length(note) > 40, do: [note: {"is too long", []}], else: []

    {:noreply,
     assign(socket, form: to_form(params, as: :post, errors: errors, action: :validate))}
  end

  defp form_code do
    """
    <.input field={@form[:note]} type="textarea" label="Note" rows="4" />\
    """
  end

  defp bare_code do
    """
    <.label for="reply">Reply</.label>
    <.textarea id="reply" name="reply" rows={2} placeholder="Write a reply" />\
    """
  end

  defp disabled_code do
    """
    <.textarea value="Replies are closed." disabled />\
    """
  end
end
