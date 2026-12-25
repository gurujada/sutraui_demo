defmodule SutrauiDemoWeb.Components.ToastLive do
  use SutrauiDemoWeb, :live_view

  alias SutraUI.Toast

  @messages %{
    "info" => {:info, "A new version is available"},
    "success" => {:success, "Changes saved"},
    "warning" => {:warning, "Your session ends in 5 minutes"},
    "error" => {:error, "Could not save your changes"}
  }

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Toast")}
  end

  def handle_event("show-toast", %{"kind" => kind}, socket) do
    {kind, message} = Map.fetch!(@messages, kind)
    Toast.send(kind, message)
    {:noreply, socket}
  end

  def handle_event("upload", _params, socket) do
    Toast.send(:info, "Uploading…", id: "upload", duration: 0)
    Process.send_after(self(), :uploaded, 1500)
    {:noreply, socket}
  end

  def handle_event("delete", _params, socket) do
    Toast.send(:info, "Message deleted",
      id: "deleted",
      action: %{label: "Undo", event: "undo"},
      duration: 8000
    )

    {:noreply, socket}
  end

  def handle_event("undo", _params, socket) do
    Toast.dismiss("deleted")
    Toast.send(:success, "Message restored")
    {:noreply, socket}
  end

  def handle_event("flash", _params, socket) do
    {:noreply, put_flash(socket, :info, "Operation completed!")}
  end

  def handle_info(:uploaded, socket) do
    Toast.update("upload", kind: :success, body: "Uploaded", duration: 4000)
    {:noreply, socket}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/toast">
      <.docs_header
        title="Toast"
        description="Flashes and server-sent toasts in one stack."
      />

      <.component_demo title="Kinds" code={kinds_code()}>
        <div class="flex flex-wrap gap-4">
          <.button id="send-info" phx-click="show-toast" phx-value-kind="info">Info</.button>
          <.button phx-click="show-toast" phx-value-kind="success" variant="outline">
            Success
          </.button>
          <.button phx-click="show-toast" phx-value-kind="warning" variant="outline">
            Warning
          </.button>
          <.button phx-click="show-toast" phx-value-kind="error" variant="destructive">
            Error
          </.button>
        </div>
      </.component_demo>

      <.section_heading id="setup">Setup</.section_heading>
      <.prose>
        Put one
        <.inline_code>toast_group</.inline_code>
        in your layout. It also shows a
        notice when the connection to the server is lost.
      </.prose>

      <.code_block language="heex" code={setup_code()} />

      <.section_heading id="update">Update in Place</.section_heading>
      <.prose>
        Give a toast an id to change or dismiss it later.
      </.prose>

      <.component_demo title="Update in Place" code={update_code()}>
        <.button id="send-upload" phx-click="upload">Upload</.button>
      </.component_demo>

      <.section_heading id="action">With an Action</.section_heading>
      <.prose>
        The action button pushes an event to your LiveView.
      </.prose>

      <.component_demo title="Undo" code={action_code()}>
        <.button id="send-delete" phx-click="delete" variant="outline">Delete message</.button>
      </.component_demo>

      <.section_heading id="flash-based">Flash Messages</.section_heading>
      <.prose>
        <.inline_code>put_flash/3</.inline_code>
        messages appear in the same stack.
      </.prose>

      <.component_demo title="Flash" code={flash_code()}>
        <.button id="send-flash" phx-click="flash" variant="outline">Put flash</.button>
      </.component_demo>

      <.section_heading id="notes">Notes</.section_heading>
      <.list>
        <.list_item>
          Info and success leave after 5 seconds, warnings after 8. Errors stay until dismissed.
        </.list_item>
        <.list_item>
          Set
          <.inline_code>duration: 0</.inline_code>
          to keep a toast until it is dismissed.
        </.list_item>
        <.list_item>
          Hovering or focusing a toast pauses its timer.
        </.list_item>
        <.list_item>
          At most three are visible; older ones fold into a count. Change that with <.inline_code>max</.inline_code>, and the place with <.inline_code>corner="top-center"</.inline_code>, both on <.inline_code>toast_group</.inline_code>.
        </.list_item>
      </.list>
    </Layouts.docs>
    """
  end

  defp kinds_code do
    """
    alias SutraUI.Toast

    def handle_event("save", _params, socket) do
      Toast.send(:success, "Changes saved")
      {:noreply, socket}
    end

    # Kinds: :info, :success, :warning, :error\
    """
  end

  defp setup_code do
    """
    <.toast_group flash={@flash} live />\
    """
  end

  defp update_code do
    """
    Toast.send(:info, "Uploading…", id: "upload", duration: 0)

    # Later:
    Toast.update("upload", kind: :success, body: "Uploaded", duration: 4000)\
    """
  end

  defp action_code do
    """
    Toast.send(:info, "Message deleted",
      id: "deleted",
      action: %{label: "Undo", event: "undo"},
      duration: 8000
    )\
    """
  end

  defp flash_code do
    """
    {:noreply, put_flash(socket, :info, "Operation completed!")}\
    """
  end
end
