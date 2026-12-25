defmodule SutrauiDemoWeb.Components.TableLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    users = [
      %{id: 1, name: "Alice Johnson", email: "alice@example.com", role: "Admin"},
      %{id: 2, name: "Bob Smith", email: "bob@example.com", role: "User"},
      %{id: 3, name: "Carol White", email: "carol@example.com", role: "Editor"}
    ]

    {:ok, assign(socket, page_title: "Table", users: users, opened: nil)}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/table">
      <.docs_header title="Table" description="Rows and columns." />

      <.component_demo title="Data Table" code={data_code()}>
        <div class="w-full overflow-x-auto">
          <.data_table rows={@users} row_click={&JS.push("open", value: %{name: &1.name})}>
            <:col :let={user} label="Name">{user.name}</:col>
            <:col :let={user} label="Email">{user.email}</:col>
            <:col :let={user} label="Role">
              <.badge variant="secondary">{user.role}</.badge>
            </:col>
          </.data_table>
          <p :if={@opened} class="mt-3 text-sm text-muted-foreground">Opened {@opened}</p>
        </div>
      </.component_demo>
      <.list>
        <.list_item>
          It takes the attributes of the table Phoenix generates:
          <.inline_code>rows</.inline_code>
          (a list or a stream), <.inline_code>row_id</.inline_code>,
          <.inline_code>row_click</.inline_code>
          and <.inline_code>row_item</.inline_code>, with
          <.inline_code>:col</.inline_code>
          and
          <.inline_code>:action</.inline_code>
          slots.
        </.list_item>
        <.list_item>
          Put it in
          <.inline_code>overflow-x-auto</.inline_code>
          when it can be wider than a phone.
        </.list_item>
      </.list>

      <.item
        as="a"
        href="https://livetable.gurujada.com"
        target="_blank"
        rel="noopener"
        variant="outline"
        class="mt-6"
      >
        <:leading>
          <span class="flex size-9 items-center justify-center rounded-md bg-(--site-accent)/10 text-(--site-accent)">
            <.icon name="lucide-table-properties" class="size-4.5" />
          </span>
        </:leading>
        <:title>Need sorting, filters, search and export?</:title>
        <:description>
          LiveTable makes one from an Ecto schema. See it with a million rows.
        </:description>
        <:trailing><Layouts.library_badge /></:trailing>
      </.item>

      <.section_heading id="plain">Your Own Markup</.section_heading>

      <.component_demo title="Markup" code={plain_code()}>
        <.table>
          <thead>
            <tr>
              <th>Invoice</th><th class="text-right">Amount</th>
            </tr>
          </thead>
          <tbody>
            <tr>
              <td>INV-001</td><td class="text-right">$250.00</td>
            </tr>
            <tr>
              <td>INV-002</td><td class="text-right">$150.00</td>
            </tr>
          </tbody>
          <tfoot>
            <tr>
              <td>Total</td><td class="text-right">$400.00</td>
            </tr>
          </tfoot>
        </.table>
      </.component_demo>
    </Layouts.docs>
    """
  end

  def handle_event("open", %{"name" => name}, socket),
    do: {:noreply, assign(socket, opened: name)}

  defp data_code do
    ~S"""
    <.data_table rows={@users} row_click={&JS.navigate(~p"/users/#{&1}")}>
      <:col :let={user} label="Name">{user.name}</:col>
      <:col :let={user} label="Email">{user.email}</:col>
      <:action :let={user}><.link navigate={~p"/users/#{user}/edit"}>Edit</.link></:action>
    </.data_table>\
    """
  end

  defp plain_code do
    """
    <.table>
      <thead>...</thead>
      <tbody>...</tbody>
      <tfoot>...</tfoot>
    </.table>\
    """
  end
end
