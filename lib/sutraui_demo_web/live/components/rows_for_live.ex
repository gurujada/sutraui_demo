defmodule SutrauiDemoWeb.Components.RowsForLive do
  use SutrauiDemoWeb, :live_view

  alias SutrauiDemoWeb.DemoInvoice

  def mount(_params, _session, socket) do
    invoice = %DemoInvoice{
      lines: [
        %DemoInvoice.Line{item: "Design", price: 400},
        %DemoInvoice.Line{item: "Build", price: 1200},
        %DemoInvoice.Line{item: "Hosting, one year", price: 90}
      ]
    }

    socket = assign(socket, page_title: "Rows For", invoice: invoice)
    {:ok, show_invoice(socket, DemoInvoice.changeset(invoice, %{}))}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/rows-for">
      <.docs_header
        title="Rows For"
        description="Rows of a form that people add, remove and reorder."
      />

      <.prose>
        For a form that holds a list you do not know the length of: the lines of an invoice, the
        answers of a quiz question, the phone numbers of a contact, the steps of a recipe. All of
        it is saved together, with one button.
      </.prose>

      <.component_demo title="Invoice Lines" code={lines_code()}>
        <.form
          for={@form}
          id="invoice"
          phx-change="change"
          phx-submit="change"
          class="w-full max-w-lg"
        >
          <.rows_for
            :let={line}
            field={@form[:lines]}
            label="Lines"
            add="Add a line"
            class="sm:grid-cols-[1fr_7rem]"
          >
            <.input field={line[:item]} label="Item" />
            <.input field={line[:price]} type="number" label="Price" />
            <:empty>Nothing to bill yet.</:empty>
          </.rows_for>
          <p class="text-end text-sm text-muted-foreground">
            Total <span class="ms-2 font-medium text-foreground tabular-nums">${@total}</span>
          </p>
        </.form>
      </.component_demo>
      <.prose>
        Drag a row by its handle, or focus the handle and use the arrow keys. It is Phoenix&#39;s
        <.inline_code>inputs_for</.inline_code>
        with the buttons around it. For a list that is not in a form, use
        <.text_link
          navigate="/docs/components/sortable"
          label="Sortable"
        />.
      </.prose>

      <.section_heading id="changeset">The Changeset</.section_heading>
      <.prose>
        Ecto does the work. Name the two params; your event handlers stay as they are.
      </.prose>
      <.code_block language="elixir" code={changeset_code()} />
      <.prose>
        With <.inline_code>has_many</.inline_code>, give
        <.inline_code>with:</.inline_code>
        a function of three arguments: the third is the row&#39;s place, to keep in a
        <.inline_code>position</.inline_code>
        field.
        <.inline_code>sortable=&lbrace;false&rbrace;</.inline_code>
        takes the handle away.
      </.prose>
    </Layouts.docs>
    """
  end

  def handle_event("change", params, socket) do
    changeset = DemoInvoice.changeset(socket.assigns.invoice, params["invoice"] || %{})
    {:noreply, show_invoice(socket, Map.put(changeset, :action, :validate))}
  end

  defp show_invoice(socket, changeset) do
    lines = Ecto.Changeset.get_embed(changeset, :lines, :struct)

    assign(socket,
      form: to_form(changeset, as: :invoice),
      total: Enum.sum_by(lines, &(&1.price || 0))
    )
  end

  defp lines_code do
    """
    <.rows_for
      :let={line}
      field={@form[:lines]}
      label="Lines"
      add="Add a line"
      class="sm:grid-cols-[1fr_7rem]"
    >
      <.input field={line[:item]} label="Item" />
      <.input field={line[:price]} type="number" label="Price" />
      <:empty>Nothing to bill yet.</:empty>
    </.rows_for>\
    """
  end

  defp changeset_code do
    """
    embeds_many :lines, Line, on_replace: :delete

    def changeset(invoice, attrs) do
      invoice
      |> cast(attrs, [])
      |> cast_embed(:lines, sort_param: :lines_sort, drop_param: :lines_drop)
    end\
    """
  end
end
