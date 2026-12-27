defmodule SutrauiDemoWeb.Components.PopoverLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Popover", days: 7)}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/popover">
      <.docs_header title="Popover" description="A small panel that a button opens, next to it." />

      <.component_demo title="With a Form" code={form_code()}>
        <.popover nonce={@csp_nonce} id="range-popover" class="w-64">
          <:trigger><span class="btn-outline">Last {@days} days</span></:trigger>
          <.form for={%{}} id="range-form" phx-submit="range">
            <.input name="days" type="number" label="Days" value={@days} min="1" max="90" />
            <.button size="sm" type="submit" phx-click={SutraUI.Popover.hide_popover("range-popover")}>
              Show
            </.button>
          </.form>
        </.popover>
      </.component_demo>
      <.prose>
        The
        <.inline_code>:trigger</.inline_code>
        slot is already a button: put text, an icon or a
        <.inline_code>span</.inline_code>
        styled as one inside, not another button.
      </.prose>

      <.section_heading id="side">Side and Align</.section_heading>
      <.prose>
        It turns to the other side when there is no room.
      </.prose>

      <.component_demo title="Side and Align" code={side_code()}>
        <div class="flex flex-wrap justify-center gap-3">
          <.popover
            :for={
              {side, align} <- [
                {"bottom", "start"},
                {"bottom", "end"},
                {"right", "center"},
                {"top", "center"}
              ]
            }
            nonce={@csp_nonce}
            id={"pop-#{side}-#{align}"}
            side={side}
            align={align}
            class="w-48"
          >
            <:trigger><span class="btn-outline">{side}, {align}</span></:trigger>
            <p class="text-sm">Twelve people can see this.</p>
          </.popover>
        </div>
      </.component_demo>

      <.section_heading id="open">A Trigger That Changes</.section_heading>
      <.prose>
        The slot gets
        <.inline_code>true</.inline_code>
        while the panel is open.
      </.prose>

      <.component_demo title="Trigger State" code={open_code()}>
        <.popover nonce={@csp_nonce} id="more-popover">
          <:trigger :let={open}>
            <span class="btn-ghost">{if open, do: "Less", else: "More"}</span>
          </:trigger>
          <p class="text-sm">Created by Asha on 3 May.</p>
        </.popover>
      </.component_demo>

      <.section_heading id="which">Popover or…</.section_heading>
      <.list>
        <.list_item>
          A list of actions:
          <.text_link navigate="/docs/components/dropdown-menu" label="Dropdown Menu" />.
        </.list_item>
        <.list_item>
          A few words about a button:
          <.text_link navigate="/docs/components/tooltip" label="Tooltip" />.
        </.list_item>
        <.list_item>
          A preview of a link:
          <.text_link navigate="/docs/components/hover-card" label="Hover Card" />.
        </.list_item>
      </.list>
    </Layouts.docs>
    """
  end

  def handle_event("range", %{"days" => days}, socket) do
    {:noreply, assign(socket, days: days)}
  end

  defp form_code do
    """
    <.popover id="range" class="w-64">
      <:trigger><span class="btn-outline">Last {@days} days</span></:trigger>
      <.form for={@form} phx-submit="range">
        <.input name="days" type="number" label="Days" value={@days} />
        <.button type="submit" phx-click={hide_popover("range")}>Show</.button>
      </.form>
    </.popover>\
    """
  end

  defp side_code do
    """
    <.popover id="people" side="right" align="center">...</.popover>\
    """
  end

  defp open_code do
    """
    <.popover id="more">
      <:trigger :let={open}>
        <span class="btn-ghost">{if open, do: "Less", else: "More"}</span>
      </:trigger>
      ...
    </.popover>\
    """
  end
end
