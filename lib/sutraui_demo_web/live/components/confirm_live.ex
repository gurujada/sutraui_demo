defmodule SutrauiDemoWeb.Components.ConfirmLive do
  use SutrauiDemoWeb, :live_view

  alias SutraUI.Toast

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Confirm")}
  end

  def handle_event("retire", params, socket) do
    Toast.send(:success, "Reason: #{params["reason"]}", title: "Course retired")
    {:noreply, socket}
  end

  def handle_event("archive", _params, socket) do
    Toast.send(:success, "12 lessons archived")
    {:noreply, socket}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/confirm">
      <.docs_header
        title="Confirm"
        description="A question before something that cannot be undone, with a verb on the button instead of OK."
      />

      <.component_demo title="Confirm Dialog" code={dialog_code()}>
        <.button variant="destructive" phx-click={SutraUI.open_confirm("demo-retire")}>
          Retire course
        </.button>
        <.confirm_dialog
          id="demo-retire"
          title="Retire this course?"
          consequence="Learners keep their certificates; nobody can start it again."
          confirm="Retire"
          event="retire"
        >
          <.input name="reason" label="Reason" value="" required />
        </.confirm_dialog>
      </.component_demo>

      <.section_heading id="data-confirm">data-confirm</.section_heading>
      <.prose>
        With one
        <.inline_code>confirm_host</.inline_code>
        in the layout, every
        <.inline_code>data-confirm</.inline_code>
        opens this dialog instead of the browser's box.
      </.prose>

      <.component_demo title="data-confirm" code={data_confirm_code()}>
        <.button
          variant="outline"
          phx-click="archive"
          data-confirm="They leave the course page. You can bring them back."
          data-confirm-title="Archive 12 lessons?"
          data-confirm-verb="Archive"
          data-confirm-tone="primary"
        >
          Archive lessons
        </.button>
      </.component_demo>

      <.which_dialog />

      <.section_heading id="notes">Notes</.section_heading>
      <.list>
        <.list_item>A required field keeps the dialog open until it is filled.</.list_item>
        <.list_item>
          Say which record it is about with <.inline_code>{"values={%{id: @course.id}}"}</.inline_code>. They reach your event as strings.
        </.list_item>
        <.list_item>
          Ask only when it cannot be undone. Otherwise act, and offer Undo in a toast.
        </.list_item>
        <.list_item>For a danger action, focus starts on Keep. Escape means Keep too.</.list_item>
        <.list_item>The page behind cannot be clicked or read while the question is open.</.list_item>
      </.list>
    </Layouts.docs>
    """
  end

  defp dialog_code do
    """
    <.button variant="destructive" phx-click={SutraUI.open_confirm("retire")}>
      Retire course
    </.button>

    <.confirm_dialog
      id="retire"
      title="Retire this course?"
      consequence="Learners keep their certificates; nobody can start it again."
      confirm="Retire"
      event="retire"
    >
      <.input name="reason" label="Reason" value="" required />
    </.confirm_dialog>\
    """
  end

  defp data_confirm_code do
    """
    <%!-- once, in the layout --%>
    <.confirm_host />

    <.button
      phx-click="archive"
      data-confirm="They leave the course page. You can bring them back."
      data-confirm-title="Archive 12 lessons?"
      data-confirm-verb="Archive"
      data-confirm-tone="primary"
    >
      Archive lessons
    </.button>\
    """
  end
end
