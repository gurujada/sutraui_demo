defmodule SutrauiDemoWeb.Components.DialogLive do
  use SutrauiDemoWeb, :live_view

  @types %{name: :string, email: :string}

  def mount(_params, _session, socket) do
    {:ok,
     assign(socket,
       page_title: "Dialog",
       editing: false,
       saved: %{name: "Asha Rao", email: "asha@example.com"},
       form: nil
     )}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/dialog">
      <.docs_header
        title="Dialog"
        description="Content over the page. It stays visible in screen sharing, unlike the browser's own dialog."
      />

      <.component_demo title="Basic" code={basic_code()}>
        <.button variant="outline" phx-click={show_dialog("shortcuts")}>Keyboard shortcuts</.button>
        <.dialog id="shortcuts">
          <:title>Keyboard shortcuts</:title>
          <:description>They work on every page.</:description>
          <dl class="grid grid-cols-[1fr_auto] gap-3 text-sm">
            <dt>Search the docs</dt>
            <dd>
              <.kbd>Ctrl</.kbd>
              <.kbd>K</.kbd>
            </dd>
            <dt>Show all shortcuts</dt>
            <dd>
              <.kbd>?</.kbd>
            </dd>
          </dl>
          <:footer>
            <.button variant="outline" phx-click={hide_dialog("shortcuts")}>Close</.button>
          </:footer>
        </.dialog>
      </.component_demo>

      <.section_heading id="form">With a Form</.section_heading>
      <.prose>
        Let the server hold <.inline_code>show</.inline_code>, so the dialog closes only when the
        save worked.
        <.inline_code>on_cancel</.inline_code>
        is pushed by Escape, the backdrop and the close button.
      </.prose>

      <.component_demo title="Edit Profile" code={form_code()}>
        <div class="flex items-center gap-4 text-sm">
          <span>{@saved.name}, <span class="text-muted-foreground">{@saved.email}</span></span>
          <.button size="sm" variant="outline" phx-click="edit">Edit</.button>
        </div>

        <.dialog id="profile" show={@editing} on_cancel="cancel">
          <:title>Edit profile</:title>
          <.form
            :if={@form}
            for={@form}
            id="profile-form"
            phx-change="validate"
            phx-submit="save"
          >
            <.input field={@form[:name]} label="Name" />
            <.input field={@form[:email]} type="email" label="Email" />
          </.form>
          <:footer>
            <.button variant="outline" phx-click="cancel">Cancel</.button>
            <.button type="submit" form="profile-form">Save</.button>
          </:footer>
        </.dialog>
      </.component_demo>

      <.section_heading id="placement">Placement</.section_heading>
      <.prose>
        Where it sits on a wide screen. On a phone, all but
        <.inline_code>center</.inline_code>
        come up from the bottom.
      </.prose>

      <.component_demo title="Placement" code={placement_code()}>
        <div class="flex flex-wrap justify-center gap-3">
          <.button
            :for={{placement, label, _text} <- placements()}
            id={"open-#{placement}"}
            variant="outline"
            phx-click={show_dialog("place-#{placement}")}
          >
            {label}
          </.button>
        </div>
        <.dialog
          :for={{placement, label, text} <- placements()}
          id={"place-#{placement}"}
          placement={placement}
        >
          <:title>{label}</:title>
          <p class="text-sm text-muted-foreground">{text}</p>
        </.dialog>
      </.component_demo>

      <.which_dialog />
    </Layouts.docs>
    """
  end

  def handle_event("edit", _params, socket) do
    {:noreply, assign(socket, editing: true, form: profile_form(changeset(socket, %{})))}
  end

  def handle_event("cancel", _params, socket), do: {:noreply, assign(socket, editing: false)}

  def handle_event("validate", %{"profile" => params}, socket) do
    {:noreply, assign(socket, form: profile_form(changeset(socket, params), :validate))}
  end

  def handle_event("save", %{"profile" => params}, socket) do
    case Ecto.Changeset.apply_action(changeset(socket, params), :save) do
      {:ok, saved} -> {:noreply, assign(socket, editing: false, saved: saved)}
      {:error, changeset} -> {:noreply, assign(socket, form: profile_form(changeset))}
    end
  end

  defp changeset(socket, params) do
    {socket.assigns.saved, @types}
    |> Ecto.Changeset.cast(params, Map.keys(@types))
    |> Ecto.Changeset.validate_required([:name, :email])
    |> Ecto.Changeset.validate_format(:email, ~r/@/, message: "must have an @")
  end

  defp profile_form(changeset, action \\ nil) do
    changeset = if action, do: Map.put(changeset, :action, action), else: changeset
    to_form(changeset, as: :profile)
  end

  defp placements do
    [
      {"side", "Side", "Docked to the right, full height. For filters and details."},
      {"sheet", "Sheet", "A card here, a bottom sheet on a phone."},
      {"popover", "Popover", "Hangs under what opened it, with the page visible behind."}
    ]
  end

  defp basic_code do
    """
    <.button phx-click={show_dialog("shortcuts")}>Keyboard shortcuts</.button>

    <.dialog id="shortcuts">
      <:title>Keyboard shortcuts</:title>
      <:description>They work on every page.</:description>
      ...
      <:footer>
        <.button variant="outline" phx-click={hide_dialog("shortcuts")}>Close</.button>
      </:footer>
    </.dialog>\
    """
  end

  defp form_code do
    """
    <.dialog id="profile" show={@editing} on_cancel="cancel">
      <:title>Edit profile</:title>
      <.form for={@form} id="profile-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:name]} label="Name" />
        <.input field={@form[:email]} type="email" label="Email" />
      </.form>
      <:footer>
        <.button variant="outline" phx-click="cancel">Cancel</.button>
        <.button type="submit" form="profile-form">Save</.button>
      </:footer>
    </.dialog>

    def handle_event("save", %{"profile" => params}, socket) do
      case Accounts.update_profile(socket.assigns.profile, params) do
        {:ok, profile} -> {:noreply, assign(socket, editing: false, profile: profile)}
        {:error, changeset} -> {:noreply, assign(socket, form: to_form(changeset))}
      end
    end\
    """
  end

  defp placement_code do
    """
    <.dialog id="filters" placement="side" size="lg">...</.dialog>
    <.dialog id="share" placement="sheet">...</.dialog>
    <.dialog id="why" placement="popover">...</.dialog>\
    """
  end
end
