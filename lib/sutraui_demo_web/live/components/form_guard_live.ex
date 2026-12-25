defmodule SutrauiDemoWeb.Components.FormGuardLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok,
     assign(socket,
       page_title: "Form Guard",
       form: to_form(%{}, as: :post),
       draft: to_form(%{}, as: :draft)
     )}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/form-guard">
      <.docs_header
        title="Form Guard"
        description="Put it in the layout once. Every form then goes to its first error, and asks before unsaved work is lost."
      />
      <.code_block language="heex" code={layout_code()} />

      <.section_heading id="errors">The First Error</.section_heading>
      <.prose>
        When a save is refused, the first wrong field gets the focus and scrolls into view. There is nothing to add to a form.
      </.prose>

      <.component_demo title="Refused Save" code={error_code()}>
        <.form for={@form} id="guard-errors" phx-submit="save" class="w-full max-w-sm">
          <.input field={@form[:title]} label="Title" value="Field notes" />
          <.input field={@form[:slug]} label="Address" />
          <.input field={@form[:body]} type="textarea" label="Text" rows="6" />
          <.button type="submit">Publish</.button>
        </.form>
      </.component_demo>

      <.section_heading id="unsaved">Unsaved Work</.section_heading>
      <.prose>
        Add
        <.inline_code>data-unsaved</.inline_code>
        to a form. Type something, then follow any link on this page.
      </.prose>

      <.component_demo title="Unsaved Work" code={unsaved_code()}>
        <.form for={@draft} id="guard-unsaved" data-unsaved phx-submit="keep" class="w-full max-w-sm">
          <.input field={@draft[:note]} label="Note" />
          <div class="flex items-center gap-3">
            <.button type="submit">Save</.button>
            <.button variant="ghost" navigate="/docs/components/form-guard?left">Another page</.button>
          </div>
        </.form>
      </.component_demo>
      <.list>
        <.list_item>
          With <.text_link navigate="/docs/components/confirm" label="confirm_host" />
          in the layout the question is your own dialog. For a reload or a closed tab the browser asks in its own words.
        </.list_item>
        <.list_item>
          The value is the message: <.inline_code>data-unsaved=&quot;This post is not published.&quot;</.inline_code>.
        </.list_item>
        <.list_item>
          It never asks when your server moves the page on, or on a <.inline_code>patch</.inline_code>.
        </.list_item>
        <.list_item>
          A draft that saves itself says so with <.inline_code>JS.dispatch(&quot;sutra-ui:saved&quot;, to: &quot;#form&quot;)</.inline_code>.
        </.list_item>
      </.list>
    </Layouts.docs>
    """
  end

  def handle_event("save", %{"post" => params}, socket) do
    errors =
      for key <- [:slug, :body], params[to_string(key)] == "", do: {key, {"can't be blank", []}}

    {:noreply,
     assign(socket, form: to_form(params, as: :post, errors: errors, action: :validate))}
  end

  def handle_event("keep", %{"draft" => params}, socket) do
    SutraUI.Toast.send(:success, "Note saved")
    {:noreply, assign(socket, draft: to_form(params, as: :draft))}
  end

  defp layout_code do
    """
    <%!-- in the layout --%>
    <.form_guard />
    <.confirm_host />\
    """
  end

  defp error_code do
    """
    <.form for={@form} phx-submit="save">
      ...
    </.form>\
    """
  end

  defp unsaved_code do
    """
    <.form for={@form} id="note" data-unsaved phx-submit="save">
      ...
    </.form>\
    """
  end
end
