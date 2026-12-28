defmodule SutrauiDemoWeb.Components.ItemLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Item")}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/item">
      <.docs_header
        title="Item"
        description="One row of a list: something in front, a title, a line of text, something behind."
      />

      <.component_demo title="A List" code={list_code()}>
        <div class="grid w-full max-w-md gap-2">
          <.item :for={{name, line} <- [{"Asha Rao", "Owner"}, {"Ben Ito", "Member since May"}]}>
            <:leading><.avatar initials={String.first(name)} size="md" /></:leading>
            <:title>{name}</:title>
            <:description>{line}</:description>
            <:trailing>
              <.button
                variant="ghost"
                size="icon"
                aria-label={"Message #{name}"}
                phx-click="show_toast"
                phx-value-title={"Message to #{name}"}
              >
                <.icon name="lucide-mail" class="size-4" />
              </.button>
            </:trailing>
          </.item>
        </div>
      </.component_demo>

      <.section_heading id="whole">The Whole Row</.section_heading>
      <.prose>
        <.inline_code>as=&quot;a&quot;</.inline_code>
        takes <.inline_code>navigate</.inline_code>,
        <.inline_code>patch</.inline_code>
        or <.inline_code>href</.inline_code>;
        <.inline_code>as=&quot;button&quot;</.inline_code>
        takes <.inline_code>phx-click</.inline_code>.
      </.prose>

      <.component_demo title="Link and Button" code={link_code()}>
        <div class="grid w-full max-w-md gap-2">
          <.item as="a" navigate="/docs/components/card">
            <:leading>
              <div class="item-icon-box"><.icon name="lucide-credit-card" class="size-5" /></div>
            </:leading>
            <:title>Billing</:title>
            <:description>Plan, invoices and cards</:description>
            <:trailing><.icon name="lucide-chevron-right" class="size-4" /></:trailing>
          </.item>
          <.item
            as="button"
            variant="muted"
            class="w-full text-left"
            phx-click="show_toast"
            phx-value-title="Card added"
          >
            <:title>Add a card</:title>
          </.item>
        </div>
      </.component_demo>

      <.component_demo title="Variants" code={variants_code()}>
        <div class="grid w-full max-w-md gap-2">
          <.item :for={v <- ~w(outline muted default)} variant={v}>
            <:title>{v}</:title>
          </.item>
        </div>
      </.component_demo>
    </Layouts.docs>
    """
  end

  defp list_code do
    ~S"""
    <.item :for={person <- @people}>
      <:leading><.avatar initials={person.initials} /></:leading>
      <:title>{person.name}</:title>
      <:description>{person.role}</:description>
      <:trailing>
        <.button variant="ghost" size="icon" aria-label={"Message #{person.name}"}>...</.button>
      </:trailing>
    </.item>\
    """
  end

  defp link_code do
    """
    <.item as="a" navigate={~p"/billing"}>
      <:leading><div class="item-icon-box"><.icon name="lucide-credit-card" /></div></:leading>
      <:title>Billing</:title>
    </.item>
    <.item as="button" phx-click="add-card"><:title>Add a card</:title></.item>\
    """
  end

  defp variants_code do
    """
    <.item variant="muted"><:title>Billing</:title></.item>\
    """
  end
end
