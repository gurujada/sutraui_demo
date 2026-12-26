defmodule SutrauiDemoWeb.Components.DatePickerLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Date Picker", posted: nil)}
  end

  def handle_event("picked", params, socket) do
    {:noreply, assign(socket, posted: params["trip"])}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/date-picker">
      <.docs_header
        title="Date Picker"
        description="Date, range, time and datetime pickers: type into the segments or pick from the calendar. A bottom sheet on phones."
      />

      <.component_demo title="Date" code={date_code()}>
        <div class="w-full max-w-sm">
          <.date_picker id="demo-date" name="date" label="Due date" description="Type it or pick it." />
        </div>
      </.component_demo>

      <.section_heading id="range">Range</.section_heading>
      <.prose>Presets, and the number of days as you draw the range.</.prose>

      <.component_demo title="Range" code={range_code()}>
        <div class="w-full max-w-md">
          <.date_range_picker id="demo-range" name="period" label="Period" presets />
        </div>
      </.component_demo>

      <.section_heading id="time">Time and datetime</.section_heading>
      <.prose>
        A step of five minutes or more adds a list of times. A datetime is posted in its
        <.inline_code>zone</.inline_code>
        with that moment's offset.
      </.prose>

      <.component_demo title="Time and Datetime" code={time_code()}>
        <div class="w-full max-w-md">
          <.time_picker id="demo-time" name="opens" label="Opens" step={15} />
          <.datetime_picker id="demo-datetime" name="starts_at" label="Starts" zone="Etc/UTC" />
        </div>
      </.component_demo>

      <.section_heading id="rules">Rules</.section_heading>
      <.prose>
        Days the rules refuse are greyed out in the calendar and marked when typed.
      </.prose>

      <.component_demo title="Weekdays Only, From Today" code={rules_code()}>
        <div class="w-full max-w-sm">
          <.date_picker
            id="demo-rules"
            name="visit"
            label="Visit"
            rules={[min: :today, disabled_weekdays: [6, 7]]}
          />
        </div>
      </.component_demo>

      <.prose>
        A browser can be told to post anything, so check the same rules in the changeset. They may
        change while the page is open, for an end that depends on the start.
      </.prose>
      <.code_block language="elixir" code={changeset_code()} />

      <.section_heading id="form">In a Form</.section_heading>
      <.prose>
        <.inline_code>phx-change</.inline_code>
        gets ISO 8601 values. Pick something to see what is posted.
      </.prose>

      <.component_demo title="Posted Values" code={form_code()}>
        <.form for={%{}} id="demo-trip-form" as={:trip} phx-change="picked" class="w-full max-w-md">
          <.date_range_picker id="demo-trip" name="trip" label="Trip" />
          <p class="text-sm text-muted-foreground">
            Posted: <code id="demo-trip-posted">{inspect(@posted)}</code>
          </p>
        </.form>
      </.component_demo>

      <.section_heading id="notes">Notes</.section_heading>
      <.list>
        <.list_item>
          Weeks start on Monday;
          <.inline_code>week_start={7}</.inline_code>
          is Sunday.
        </.list_item>
        <.list_item>
          Dates are typed day first.
          <.inline_code>locale="en-US"</.inline_code>
          puts the month first, or set
          <.inline_code>config :sutra_ui, locale: "en-US"</.inline_code>
          for the whole app.
        </.list_item>
        <.list_item>
          <.inline_code>presets</.inline_code>
          puts the usual quick choices over the calendar, or give it a list of your own.
        </.list_item>
      </.list>
    </Layouts.docs>
    """
  end

  defp date_code do
    """
    <.date_picker id="due" name="date" label="Due date" description="Type it or pick it." />\
    """
  end

  defp range_code do
    """
    <.date_range_picker id="period" name="period" label="Period" presets />\
    """
  end

  defp time_code do
    """
    <.time_picker id="opens" name="opens" label="Opens" step={15} />
    <.datetime_picker id="starts" name="starts_at" label="Starts" zone="Etc/UTC" />\
    """
  end

  defp rules_code do
    """
    <.date_picker
      id="visit"
      name="visit"
      label="Visit"
      rules={[min: :today, disabled_weekdays: [6, 7]]}
    />\
    """
  end

  defp changeset_code do
    """
    @rules [min: :today, disabled_weekdays: [6, 7]]

    changeset |> SutraUI.DateRules.validate(:due, @rules, zone: "Asia/Kolkata")\
    """
  end

  defp form_code do
    """
    <.form for={@form} phx-change="picked">
      <.date_range_picker field={@form[:trip]} label="Trip" />
    </.form>\
    """
  end
end
