defmodule SutrauiDemoWeb.Components.FileUploadLive do
  use SutrauiDemoWeb, :live_view

  alias SutraUI.Toast

  def mount(_params, _session, socket) do
    socket =
      socket
      |> assign(page_title: "File Upload")
      |> allow_upload(:documents,
        accept: ~w(.pdf .png .zip),
        max_entries: 3,
        max_file_size: 10_000_000
      )
      |> allow_upload(:avatar,
        accept: ~w(.jpg .jpeg .png),
        max_entries: 1,
        max_file_size: 2_000_000
      )

    {:ok, socket}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/file-upload">
      <.docs_header title="File Upload" description="A place to drop files, for LiveView uploads." />

      <.component_demo title="Files" code={files_code()}>
        <form
          id="documents-form"
          phx-change="validate-documents"
          phx-submit="save-documents"
          class="w-full max-w-lg"
        >
          <.file_upload
            nonce={@csp_nonce}
            upload={@uploads.documents}
            label="Drop documents here"
            description="Up to three. PDF, PNG or ZIP, 10 MB each."
          />
          <.button type="submit" class="mt-4">Save</.button>
        </form>
      </.component_demo>
      <.prose>
        The form and three handlers are yours: LiveView starts an upload only inside a form with <.inline_code>phx-change</.inline_code>.
      </.prose>
      <.code_block language="elixir" code={server_code()} />

      <.section_heading id="images">Previews</.section_heading>

      <.component_demo title="Photo" code={images_code()}>
        <form
          id="avatar-form"
          phx-change="validate-avatar"
          phx-submit="save-avatar"
          class="w-full max-w-sm"
        >
          <.file_upload
            nonce={@csp_nonce}
            upload={@uploads.avatar}
            label="Profile photo"
            description="JPG or PNG, 2 MB."
            thumbnail
          />
          <.button type="submit" class="mt-4">Save</.button>
        </form>
      </.component_demo>

      <.section_heading id="own">Your Own Look</.section_heading>
      <.prose>
        The
        <.inline_code>:drop_content</.inline_code>
        slot replaces what is in the box, and
        <.inline_code>:entry</.inline_code>
        each chosen file.
      </.prose>
      <.code_block language="heex" code={own_code()} />
    </Layouts.docs>
    """
  end

  def handle_event("validate-documents", _params, socket), do: {:noreply, socket}
  def handle_event("save-documents", _params, socket), do: {:noreply, save(socket, :documents)}

  def handle_event("validate-avatar", _params, socket), do: {:noreply, socket}
  def handle_event("save-avatar", _params, socket), do: {:noreply, save(socket, :avatar)}

  def handle_event("cancel-upload", %{"upload" => upload, "ref" => ref}, socket) do
    {:noreply, cancel_upload(socket, String.to_existing_atom(upload), ref)}
  end

  # The demo keeps nothing: a consumed file is deleted.
  defp save(socket, name) do
    names =
      consume_uploaded_entries(socket, name, fn _meta, entry -> {:ok, entry.client_name} end)

    if names != [], do: Toast.send(:success, "Received #{Enum.join(names, ", ")}")
    socket
  end

  defp files_code do
    """
    <form phx-change="validate" phx-submit="save">
      <.file_upload
        upload={@uploads.documents}
        label="Drop documents here"
        description="Up to three. PDF, PNG or ZIP, 10 MB each."
      />
      <.button type="submit">Save</.button>
    </form>\
    """
  end

  defp server_code do
    """
    def mount(_params, _session, socket) do
      {:ok,
       allow_upload(socket, :documents,
         accept: ~w(.pdf .png .zip),
         max_entries: 3,
         max_file_size: 10_000_000
       )}
    end

    def handle_event("validate", _params, socket), do: {:noreply, socket}

    # the X beside a file; cancel_event changes the name
    def handle_event("cancel-upload", %{"upload" => _name, "ref" => ref}, socket) do
      {:noreply, cancel_upload(socket, :documents, ref)}
    end

    def handle_event("save", _params, socket) do
      paths = consume_uploaded_entries(socket, :documents, &MyApp.Files.store/2)
      {:noreply, assign(socket, paths: paths)}
    end\
    """
  end

  defp images_code do
    """
    <.file_upload upload={@uploads.avatar} label="Profile photo" thumbnail />\
    """
  end

  defp own_code do
    """
    <.file_upload upload={@uploads.documents}>
      <:drop_content>Drop your files here</:drop_content>
      <:entry :let={%{entry: entry}}>{entry.client_name}: {entry.progress}%</:entry>
    </.file_upload>\
    """
  end
end
