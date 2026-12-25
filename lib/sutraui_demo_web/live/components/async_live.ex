defmodule SutrauiDemoWeb.Components.AsyncLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, socket |> assign(page_title: "Async") |> load("load")}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/async">
      <.docs_header
        title="Async"
        description="A value that loads: on its way, failed, empty or there."
      />

      <.component_demo title="Loading and Trying Again" code={async_code()}>
        <div class="w-full max-w-sm">
          <.async :let={people} assign={@people} retry="load">
            <ul class="grid gap-2">
              <li :for={name <- people} class="flex items-center gap-3 text-sm">
                <.avatar initials={String.first(name)} size="sm" /> {name}
              </li>
            </ul>
            <:empty>Nobody has joined yet.</:empty>
          </.async>
          <div class="mt-6 flex flex-wrap gap-2 border-t border-border pt-4">
            <.button
              :for={
                {what, label} <- [{"load", "Load"}, {"fail", "Fail"}, {"none", "Come back empty"}]
              }
              size="sm"
              variant="outline"
              phx-click={what}
            >
              {label}
            </.button>
          </div>
        </div>
      </.component_demo>
      <.prose>
        It draws the states of <.inline_code>assign_async</.inline_code>. Loading again keeps the old value, dimmed, until the new one is there; without
        <.inline_code>retry</.inline_code>
        a failure has no button.
      </.prose>

      <.section_heading id="shape">In the Shape of What Comes</.section_heading>
      <.prose>
        A
        <.inline_code>:loading</.inline_code>
        slot of <.text_link navigate="/docs/components/skeleton" label="Skeletons" />
        keeps the page from jumping.
      </.prose>

      <.component_demo title="Skeletons" code={loading_code()}>
        <.async assign={Phoenix.LiveView.AsyncResult.loading()} class="w-full max-w-sm">
          loaded
          <:loading>
            <div class="grid gap-3">
              <div :for={width <- ["w-32", "w-40", "w-24"]} class="flex items-center gap-3">
                <.skeleton width="w-8" height="h-8" radius="full" /><.skeleton
                  width={width}
                  height="h-4"
                />
              </div>
            </div>
          </:loading>
        </.async>
      </.component_demo>
    </Layouts.docs>
    """
  end

  def handle_event(what, _params, socket) when what in ~w(load fail none),
    do: {:noreply, load(socket, what)}

  defp load(socket, what) do
    assign_async(socket, :people, fn ->
      Process.sleep(900)

      case what do
        "load" -> {:ok, %{people: ["Asha Rao", "Ben Ito", "Carla Diaz"]}}
        "none" -> {:ok, %{people: []}}
        "fail" -> {:error, :unavailable}
      end
    end)
  end

  defp async_code do
    """
    <.async :let={people} assign={@people} retry="load">
      <.item :for={person <- people}>...</.item>
      <:empty>Nobody has joined yet.</:empty>
    </.async>

    def mount(_params, _session, socket), do: {:ok, load(socket)}
    def handle_event("load", _params, socket), do: {:noreply, load(socket)}

    defp load(socket) do
      assign_async(socket, :people, fn -> {:ok, %{people: Team.list_people()}} end)
    end\
    """
  end

  defp loading_code do
    """
    <.async :let={people} assign={@people}>
      ...
      <:loading>
        <.skeleton :for={_ <- 1..3} height="h-8" />
      </:loading>
    </.async>\
    """
  end
end
