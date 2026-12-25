defmodule SutrauiDemoWeb.Components.SelectLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Select")}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/select">
      <.docs_header
        title="Select"
        description="One or many out of a list that is already on the page."
      />

      <.component_demo title="In a Form" code={form_code()}>
        <div class="w-full max-w-sm">
          <.input
            type="select"
            name="role"
            label="Role"
            prompt="Choose a role"
            options={[{"Admin", "admin"}, {"Member", "member"}, {"Guest", "guest", disabled: true}]}
          />
        </div>
      </.component_demo>
      <.prose>
        <.inline_code>&lt;.select&gt;</.inline_code>
        is the same control without the label and messages. It takes <.inline_code>field</.inline_code>, or <.inline_code>id</.inline_code>,
        <.inline_code>name</.inline_code>
        and <.inline_code>value</.inline_code>. For a list your server searches, use
        <.text_link navigate="/docs/components/live-select" label="Live Select" />.
      </.prose>

      <.section_heading id="many">Many, and Search</.section_heading>
      <.prose>
        A search box shows from ten options on;
        <.inline_code>searchable</.inline_code>
        forces it.
      </.prose>

      <.component_demo title="Many" code={many_code()}>
        <div class="w-full max-w-sm">
          <.select
            id="fruit"
            name="fruit[]"
            label="Fruit"
            multiple
            value={["Apple", "Fig"]}
            options={[
              "Apple",
              "Apricot",
              "Banana",
              "Cherry",
              "Fig",
              "Grape",
              "Lemon",
              "Mango",
              "Orange",
              "Peach"
            ]}
          />
        </div>
      </.component_demo>

      <.section_heading id="groups">Groups</.section_heading>

      <.component_demo title="Groups" code={groups_code()}>
        <div class="w-full max-w-sm">
          <.select
            id="city"
            name="city"
            label="City"
            options={[{"India", ["Delhi", "Mumbai"]}, {"Japan", ["Osaka", "Tokyo"]}]}
          />
        </div>
      </.component_demo>

      <.section_heading id="markup">Options with Markup</.section_heading>
      <.prose>
        Write the options yourself.
        <.inline_code>selected_label</.inline_code>
        is what the button shows for the current value.
      </.prose>

      <.component_demo title="Markup" code={markup_code()}>
        <div class="w-full max-w-sm">
          <.select id="status" name="status" value="open" selected_label="Open">
            <.select_option
              :for={
                {value, label, tone} <- [
                  {"open", "Open", "bg-success"},
                  {"closed", "Closed", "bg-muted-foreground"}
                ]
              }
              value={value}
              label={label}
            >
              <span class={["size-2 rounded-full", tone]}></span> {label}
            </.select_option>
          </.select>
        </div>
      </.component_demo>
    </Layouts.docs>
    """
  end

  defp form_code do
    """
    <.input
      field={@form[:role]}
      type="select"
      label="Role"
      prompt="Choose a role"
      options={[{"Admin", "admin"}, {"Member", "member"}, {"Guest", "guest", disabled: true}]}
    />\
    """
  end

  defp many_code do
    """
    <.select field={@form[:fruit]} label="Fruit" multiple options={@fruit} />\
    """
  end

  defp groups_code do
    """
    <.select
      field={@form[:city]}
      label="City"
      options={[{"India", ["Delhi", "Mumbai"]}, {"Japan", ["Osaka", "Tokyo"]}]}
    />\
    """
  end

  defp markup_code do
    """
    <.select id="status" name="status" value={@status} selected_label="Open">
      <.select_option value="open" label="Open">
        <span class="size-2 rounded-full bg-success"></span> Open
      </.select_option>
    </.select>\
    """
  end
end
