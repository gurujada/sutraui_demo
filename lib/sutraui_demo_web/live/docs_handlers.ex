defmodule SutrauiDemoWeb.DocsHandlers do
  @moduledoc """
  Common event handlers for documentation pages.
  Add `on_mount SutrauiDemoWeb.DocsHandlers` to LiveViews that use component demos.
  """

  import Phoenix.LiveView

  alias SutraUI.Toast

  def on_mount(:default, _params, _session, socket) do
    socket =
      attach_hook(socket, :docs_handlers, :handle_event, fn
        "show_toast", %{"title" => title}, socket ->
          Toast.send(:success, title, duration: 3000)
          {:halt, socket}

        _event, _params, socket ->
          {:cont, socket}
      end)

    {:cont, socket}
  end
end
