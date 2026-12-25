defmodule SutrauiDemoWeb.Components.TooltipLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Tooltip")}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/tooltip">
      <.docs_header title="Tooltip" description="A few words about a control, on hover or focus." />

      <.component_demo title="Icon Buttons" code={icons_code()}>
        <div class="flex items-center gap-2">
          <.tooltip
            :for={
              {name, icon} <- [
                {"Bold", "lucide-bold"},
                {"Italic", "lucide-italic"},
                {"Underline", "lucide-underline"}
              ]
            }
            id={"tip-#{icon}"}
            tooltip={name}
          >
            <.button variant="ghost" size="icon" aria-label={name}>
              <.icon name={icon} class="size-4" />
            </.button>
          </.tooltip>
        </div>
      </.component_demo>

      <.section_heading id="side">Side</.section_heading>
      <.prose>
        It turns to the other side when there is no room.
      </.prose>

      <.component_demo title="Side" code={side_code()}>
        <div class="flex flex-wrap justify-center gap-3">
          <.tooltip
            :for={side <- ~w(top right bottom left)}
            id={"tip-#{side}"}
            side={side}
            tooltip="Saves a draft"
          >
            <.button variant="outline">{String.capitalize(side)}</.button>
          </.tooltip>
        </div>
      </.component_demo>

      <.section_heading id="notes">Notes</.section_heading>
      <.list>
        <.list_item>
          An icon button still needs its <.inline_code>aria-label</.inline_code>: the tooltip describes it, it does not name it.
        </.list_item>
        <.list_item>
          A phone has no hover. For anything people need, use text or a
          <.text_link navigate="/docs/components/popover" label="Popover" />.
        </.list_item>
      </.list>
    </Layouts.docs>
    """
  end

  defp icons_code do
    """
    <.tooltip id="bold-tip" tooltip="Bold">
      <.button variant="ghost" size="icon" aria-label="Bold">
        <.icon name="lucide-bold" class="size-4" />
      </.button>
    </.tooltip>\
    """
  end

  defp side_code do
    """
    <.tooltip id="save-tip" tooltip="Saves a draft" side="right">
      <.button variant="outline">Save</.button>
    </.tooltip>\
    """
  end
end
