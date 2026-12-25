defmodule SutrauiDemoWeb.Components.ProgressLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Progress", value: 40)}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/progress">
      <.docs_header title="Progress" description="How far something is." />

      <.component_demo title="With a Label" code={label_code()}>
        <div class="grid w-full max-w-sm gap-4">
          <div class="grid gap-2">
            <div class="flex justify-between text-sm">
              <span>Importing contacts</span>
              <span class="text-muted-foreground tabular-nums">{@value}%</span>
            </div>
            <.progress value={@value} aria_label="Importing contacts" />
          </div>
          <div class="flex gap-2">
            <.button size="sm" variant="outline" phx-click="step" phx-value-by="-20">Back</.button>
            <.button size="sm" variant="outline" phx-click="step" phx-value-by="20">Forward</.button>
          </div>
        </div>
      </.component_demo>
      <.prose>
        Give it an <.inline_code>aria_label</.inline_code>: without one, a screen reader says only the number. When you cannot tell how far it is, use a
        <.text_link navigate="/docs/components/spinner" label="Spinner" />.
      </.prose>

      <.component_demo title="Sizes" code={sizes_code()}>
        <div class="grid w-full max-w-sm gap-5">
          <.progress :for={size <- ~w(sm default lg xl)} size={size} value={60} aria_label={size} />
        </div>
      </.component_demo>
    </Layouts.docs>
    """
  end

  def handle_event("step", %{"by" => by}, socket) do
    {:noreply, update(socket, :value, &((&1 + String.to_integer(by)) |> max(0) |> min(100)))}
  end

  defp label_code do
    """
    <.progress value={@percent} aria_label="Importing contacts" />\
    """
  end

  defp sizes_code do
    """
    <.progress size="sm" value={60} />\
    """
  end
end
