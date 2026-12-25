defmodule SutrauiDemoWeb.Components.ActivityLive do
  use SutrauiDemoWeb, :live_view

  alias SutrauiDemoWeb.DemoPlayer

  # Each row: title, detail once it is done, time, and how it ends.
  @steps [
    {"Read the request", "Found three things to change.", "0.4s", "complete"},
    {"Search the docs", "Two pages match.", "1.2s", "complete"},
    {"Fetch the reference", "The site did not answer. Carried on without it.", "5.0s", "error"},
    {"Update the page", "Changed 4 files.", "2.1s", "complete"},
    {"Run the tests", "All green.", "3.8s", "complete"}
  ]

  @builds [{"Build", "12s"}, {"Test", "31s"}, {"Deploy", "8s"}]

  @tools [
    {"lucide-search", "Search the docs"},
    {"lucide-file-text", "Read 3 files"},
    {"lucide-pencil", "Edit the page"}
  ]

  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(page_title: "Activity")
     |> DemoPlayer.init(
       agent: {length(@steps), 1200},
       compact: {length(@builds), 1000},
       tools: {length(@tools), 1000}
     )}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/activity">
      <.docs_header
        title="Activity"
        description="Progress people can read: agent work, jobs and other tasks with steps."
      />

      <.component_demo title="Agent Activity" code={activity_code()}>
        <.play_in_view demo={:agent} class="max-w-md">
          <.activity class="min-h-76">
            <:item
              :for={row <- rows(DemoPlayer.step(@play, :agent))}
              id={row.id}
              status={row.status}
              time={row.time}
            >
              <h4>{row.title}</h4>
              <p :if={row.detail}>{row.detail}</p>
            </:item>
          </.activity>
        </.play_in_view>
      </.component_demo>

      <.section_heading id="compact">Compact</.section_heading>
      <.prose>
        <.inline_code>compact</.inline_code>
        is for side panels and other tight places.
      </.prose>

      <.component_demo title="Compact" code={compact_code()}>
        <.play_in_view demo={:compact} class="max-w-xs">
          <.activity compact>
            <:item
              :for={{{title, time}, index} <- builds()}
              status={status(index, DemoPlayer.step(@play, :compact))}
              time={if index < DemoPlayer.step(@play, :compact), do: time}
            >
              {title}
            </:item>
          </.activity>
        </.play_in_view>
      </.component_demo>

      <.section_heading id="markers">Your Own Markers</.section_heading>
      <.prose>
        Give a row its own
        <.inline_code>:marker</.inline_code>
        with <.inline_code>.activity_item</.inline_code>, for example the tool a step uses.
      </.prose>

      <.component_demo title="Tool Markers" code={markers_code()}>
        <.play_in_view demo={:tools} class="max-w-md">
          <.activity>
            <.activity_item
              :for={{{icon, title}, index} <- tools()}
              status={status(index, DemoPlayer.step(@play, :tools))}
            >
              <:marker>
                <span class="activity-marker-icon"><.icon name={icon} class="size-3.5" /></span>
              </:marker>
              {title}
            </.activity_item>
          </.activity>
        </.play_in_view>
      </.component_demo>

      <.section_heading id="notes">Notes</.section_heading>
      <.list>
        <.list_item>
          Show what was done, not private reasoning.
        </.list_item>
        <.list_item>
          Each status is an icon, a colour and a word for screen readers.
        </.list_item>
        <.list_item>
          For things that already happened, use
          <.text_link navigate="/docs/components/timeline" label="Timeline" />.
        </.list_item>
      </.list>
    </Layouts.docs>
    """
  end

  # Steps before `step` are over, the one at `step` runs, the rest wait.
  defp rows(step) do
    for {{title, detail, time, ending}, index} <- Enum.with_index(@steps) do
      done? = index < step

      %{
        id: "agent-step-#{index}",
        title: title,
        status: if(done?, do: ending, else: status(index, step)),
        detail: if(done?, do: detail),
        time: if(done?, do: time)
      }
    end
  end

  defp status(index, step) when index < step, do: "complete"
  defp status(index, index), do: "running"
  defp status(_index, _step), do: "pending"

  defp builds, do: Enum.with_index(@builds)
  defp tools, do: Enum.with_index(@tools)

  defp activity_code do
    """
    <.activity>
      <:item :for={step <- @steps} id={step.id} status={step.status} time={step.time}>
        <h4>{step.title}</h4>
        <p :if={step.detail}>{step.detail}</p>
      </:item>
    </.activity>\
    """
  end

  defp compact_code do
    """
    <.activity compact>
      <:item status="complete" time="12s">Build</:item>
      <:item status="running" time="4s">Test</:item>
      <:item>Deploy</:item>
    </.activity>\
    """
  end

  defp markers_code do
    """
    <.activity>
      <.activity_item :for={step <- @steps} status={step.status}>
        <:marker>
          <span class="activity-marker-icon"><.icon name={step.icon} class="size-3.5" /></span>
        </:marker>
        {step.title}
      </.activity_item>
    </.activity>\
    """
  end
end
