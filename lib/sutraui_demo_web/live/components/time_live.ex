defmodule SutrauiDemoWeb.Components.TimeLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    now = DateTime.utc_now()

    {:ok,
     assign(socket,
       page_title: "Time",
       now: now,
       just_now: DateTime.add(now, -20, :second),
       earlier: DateTime.add(now, -3, :hour),
       soon: DateTime.add(now, 2, :day),
       old: DateTime.add(now, -40, :day)
     )}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/time">
      <.docs_header
        title="Time"
        description="Relative times that keep themselves up to date, and times in the place they belong to."
      />

      <.component_demo title="Relative Time" code={relative_code()}>
        <dl class="grid w-full max-w-xs divide-y text-sm">
          <div
            :for={
              {label, at} <- [
                {"Saved", @just_now},
                {"Last deploy", @earlier},
                {"Trial ends", @soon},
                {"Joined", @old}
              ]
            }
            class="flex justify-between py-2.5"
          >
            <dt>{label}</dt>
            <dd class="text-muted-foreground"><.relative_time at={at} /></dd>
          </div>
        </dl>
      </.component_demo>

      <.prose>
        After seven days it shows the date.
        <.inline_code>until</.inline_code>
        changes that, in seconds.
      </.prose>

      <.section_heading id="short">Short</.section_heading>
      <.prose>For tables and other tight places.</.prose>

      <.component_demo title="Short" code={short_code()}>
        <div class="flex gap-6 text-sm">
          <.relative_time at={@just_now} length={:short} />
          <.relative_time at={@earlier} length={:short} />
          <.relative_time at={@soon} length={:short} />
        </div>
      </.component_demo>

      <.section_heading id="local">In One Zone</.section_heading>
      <.prose>
        A time shows in the zone of the place it belongs to, so everyone reads the same one. When
        your browser is in another zone, your own time is added after it. Any zone but UTC needs a
        time zone database, such as <.inline_code>tz</.inline_code>.
      </.prose>

      <.component_demo title="Local Time" code={local_code()}>
        <p class="text-sm"><.local_time at={@now} zone="Etc/UTC" format={:day_time} /></p>
      </.component_demo>
    </Layouts.docs>
    """
  end

  defp relative_code do
    """
    <.relative_time at={@post.inserted_at} />\
    """
  end

  defp short_code do
    """
    <.relative_time at={@post.inserted_at} length={:short} />\
    """
  end

  defp local_code do
    """
    <.local_time at={@event.starts_at} zone="Asia/Kolkata" format={:day_time} />\
    """
  end
end
