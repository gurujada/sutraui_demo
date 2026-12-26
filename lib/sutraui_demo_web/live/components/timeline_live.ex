defmodule SutrauiDemoWeb.Components.TimelineLive do
  use SutrauiDemoWeb, :live_view

  @faces %{
    "alex" => "photo-1472099645785-5658abf4ff4e",
    "sarah" => "photo-1494790108377-be9c29b29330",
    "mike" => "photo-1507003211169-0a1dd7228f2d"
  }

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Timeline")}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/timeline">
      <.docs_header title="Timeline" description="What happened, and when." />

      <.component_demo title="Basic" code={basic_code()}>
        <.timeline class="w-full max-w-md">
          <:item time="2 hours ago" current>
            <h4>Version 2.4 is out</h4>
            <p>Faster search, and drafts that save themselves.</p>
          </:item>
          <:item time="Tuesday">
            <h4>Passed review</h4>
            <p>Two small changes to the empty states.</p>
          </:item>
          <:item time="12 Dec">
            <h4>Work began</h4>
          </:item>
        </.timeline>
      </.component_demo>
      <.list>
        <.list_item>
          <.inline_code>current</.inline_code>
          fills the marker of the one that is now.
        </.list_item>
      </.list>

      <.section_heading id="icons">Icons</.section_heading>
      <.prose>
        The
        <.inline_code>:marker</.inline_code>
        slot draws every marker, and reads the item's <.inline_code>icon</.inline_code>.
      </.prose>

      <.component_demo title="Icons" code={icons_code()}>
        <.timeline class="w-full max-w-md">
          <:marker :let={item}>
            <span class="timeline-marker-icon"><.icon name={item.icon} class="size-3.5" /></span>
          </:marker>
          <:item time="09:12" icon="lucide-truck" current>
            <h4>Out for delivery</h4>
            <p>With Ravi, between 11:00 and 13:00.</p>
          </:item>
          <:item time="06:40" icon="lucide-warehouse">
            <h4>Arrived in Hyderabad</h4>
          </:item>
          <:item time="Yesterday" icon="lucide-package">
            <h4>Packed</h4>
            <p>Two parcels, 1.4 kg.</p>
          </:item>
        </.timeline>
      </.component_demo>

      <.section_heading id="people">People</.section_heading>
      <.prose>
        An avatar can be the marker. What is beside it is your own markup.
      </.prose>

      <.component_demo title="People" code={people_code()}>
        <.timeline class="w-full max-w-md">
          <:marker :let={item}><.avatar src={face(item.icon)} alt="" size="sm" /></:marker>
          <:item time="12 min" icon="mike">
            <p><strong>Mike Ross</strong> merged <strong>Quieter menus</strong></p>
          </:item>
          <:item time="1 hour" icon="sarah">
            <p><strong>Sarah Lee</strong> left a comment</p>
            <div class="mt-1.5 rounded-lg border bg-card px-3.5 py-2.5 leading-6">
              Looks good. The empty state is much clearer now.
            </div>
          </:item>
          <:item time="3 hours" icon="alex">
            <p><strong>Alex Morgan</strong> asked for a review</p>
          </:item>
        </.timeline>
      </.component_demo>

      <.section_heading id="notes">Notes</.section_heading>
      <.list>
        <.list_item>
          For steps that are still running, use
          <.text_link navigate="/docs/components/activity" label="Activity" />.
        </.list_item>
      </.list>
    </Layouts.docs>
    """
  end

  defp face(name),
    do: "https://images.unsplash.com/#{@faces[name]}?w=64&h=64&fit=crop&crop=face"

  defp basic_code do
    """
    <.timeline>
      <:item time="2 hours ago" current>
        <h4>Version 2.4 is out</h4>
        <p>Faster search, and drafts that save themselves.</p>
      </:item>
      <:item time="Tuesday">
        <h4>Passed review</h4>
        <p>Two small changes to the empty states.</p>
      </:item>
      <:item time="12 Dec">
        <h4>Work began</h4>
      </:item>
    </.timeline>\
    """
  end

  defp icons_code do
    """
    <.timeline>
      <:marker :let={item}>
        <span class="timeline-marker-icon"><.icon name={item.icon} /></span>
      </:marker>
      <:item time="09:12" icon="lucide-truck" current>
        <h4>Out for delivery</h4>
        <p>With Ravi, between 11:00 and 13:00.</p>
      </:item>
      <:item time="06:40" icon="lucide-warehouse">
        <h4>Arrived in Hyderabad</h4>
      </:item>
    </.timeline>\
    """
  end

  defp people_code do
    """
    <.timeline>
      <:marker :let={item}><.avatar src={item.icon} alt="" size="sm" /></:marker>
      <:item :for={event <- @events} time={event.when} icon={event.person.photo}>
        <p><strong>{event.person.name}</strong> {event.what}</p>
      </:item>
    </.timeline>\
    """
  end
end
