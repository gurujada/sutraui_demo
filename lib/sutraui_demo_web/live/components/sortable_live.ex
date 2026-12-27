defmodule SutrauiDemoWeb.Components.SortableLive do
  use SutrauiDemoWeb, :live_view

  alias SutraUI.Toast

  @chapters ["Choosing paper", "Folding the sheets", "Sewing on tapes", "Gluing the spine"]

  @photos [
    {"Mountains", "photo-1506905925346-21bda4d32df4"},
    {"Lake", "photo-1501785888041-af3ef285b470"},
    {"Forest", "photo-1441974231531-c6227db76b6e"},
    {"Beach", "photo-1507525428034-b723cf961d3e"},
    {"Valley", "photo-1469474968028-56623f02e42e"},
    {"Desert", "photo-1509316785289-025f5b846b35"}
  ]

  @tiles [
    {"Orders", "128"},
    {"Income", "$9,400"},
    {"Visitors", "3,210"},
    {"Refunds", "4"},
    {"In stock", "86%"},
    {"Reviews", "4.8"}
  ]

  def mount(_params, _session, socket) do
    {:ok,
     assign(socket,
       page_title: "Sortable",
       chapters: named(@chapters),
       pages: named(["Cover", "Contents", "Introduction", "Index"]),
       photos:
         for({{title, src}, i} <- Enum.with_index(@photos), do: %{id: i, title: title, src: src}),
       tiles:
         for(
           {{title, value}, i} <- Enum.with_index(@tiles),
           do: %{id: i, title: title, value: value}
         )
     )}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/sortable">
      <.docs_header title="Sortable" description="A list that people put in order, saved as they go." />

      <.component_demo title="A List" code={list_code()}>
        <div class="w-full max-w-sm">
          <.sortable
            :let={chapter}
            id="chapters"
            items={@chapters}
            item_label={& &1.title}
            on_move="move_chapter"
          >
            <span class="text-sm font-medium">{chapter.title}</span>
          </.sortable>
          <p class="mt-4 text-sm text-muted-foreground">
            On the server: {Enum.map_join(@chapters, ", ", & &1.title)}
          </p>
        </div>
      </.component_demo>
      <.list>
        <.list_item>
          Drag the handle, or focus it and use the arrow keys. Escape puts back what is in your hand.
        </.list_item>
        <.list_item>
          For rows of a form, use
          <.text_link navigate="/docs/components/rows-for" label="Rows For" />.
        </.list_item>
      </.list>

      <.section_heading id="event">The Event</.section_heading>
      <.prose>
        The item and its new place, counted from 0. If you save the whole order at once, it is there as <.inline_code>"ids"</.inline_code>.
      </.prose>
      <.code_block language="elixir" code={event_code()} />

      <.section_heading id="row">Side by Side</.section_heading>
      <.prose>
        Lay the items out with your classes; the dragging follows.
        <.inline_code>handle="corner"</.inline_code>
        puts the handle over a card or a picture.
      </.prose>
      <.component_demo title="Photos" code={photos_code()}>
        <.sortable
          :let={photo}
          id="photos"
          items={@photos}
          item_label={& &1.title}
          on_move="move_photo"
          handle="corner"
          class="flex w-full gap-3 overflow-x-auto p-1 pb-3"
          item_class="w-36 shrink-0 overflow-hidden p-0"
        >
          <img
            src={"https://images.unsplash.com/#{photo.src}?w=288&h=192&fit=crop"}
            alt=""
            draggable="false"
            class="h-24 w-full object-cover"
          />
          <p class="px-3 py-2 text-sm font-medium">{photo.title}</p>
        </.sortable>
      </.component_demo>

      <.section_heading id="grid">On Several Lines</.section_heading>
      <.prose>
        For cards of about one size. The arrow keys go left and right, and a line up or down.
      </.prose>
      <.component_demo title="Dashboard" code={tiles_code()}>
        <.sortable
          :let={tile}
          id="tiles"
          items={@tiles}
          item_label={& &1.title}
          on_move="move_tile"
          handle="corner"
          class="grid w-full grid-cols-2 gap-3 sm:grid-cols-3"
          item_class="p-4"
        >
          <p class="text-sm text-muted-foreground">{tile.title}</p>
          <p class="mt-1 text-xl font-semibold tabular-nums">{tile.value}</p>
        </.sortable>
      </.component_demo>

      <.section_heading id="refuse">When the Server Says No</.section_heading>
      <.prose>
        Leave the list as it was, and the item goes back. Here the cover stays first.
      </.prose>
      <.component_demo title="The Cover Stays First" code={refuse_code()}>
        <.sortable
          :let={page}
          id="pages"
          items={@pages}
          item_label={& &1.title}
          on_move="move_page"
          class="w-full max-w-sm"
        >
          <span class="text-sm font-medium">{page.title}</span>
        </.sortable>
      </.component_demo>
      <.list>
        <.list_item>
          A stream works too. There is no list to compare then, so refuse with <.inline_code>{"{:reply, %{moved: false}, socket}"}</.inline_code>.
        </.list_item>
        <.list_item>
          Not included: dragging from one list to another.
        </.list_item>
      </.list>
    </Layouts.docs>
    """
  end

  def handle_event("move_chapter", move, socket), do: {:noreply, move(socket, :chapters, move)}
  def handle_event("move_photo", move, socket), do: {:noreply, move(socket, :photos, move)}
  def handle_event("move_tile", move, socket), do: {:noreply, move(socket, :tiles, move)}

  def handle_event("move_page", %{"ids" => [first | _]} = move, socket) do
    if first == to_string(hd(socket.assigns.pages).id) do
      {:noreply, move(socket, :pages, move)}
    else
      Toast.send(:error, "The cover stays first")
      {:noreply, socket}
    end
  end

  # The ids come from the browser: what is not in the list is left alone.
  defp move(socket, key, %{"id" => id, "to" => to}) when is_integer(to) do
    update(socket, key, fn items ->
      case Enum.split_with(items, &(to_string(&1.id) == id)) do
        {[item], rest} -> List.insert_at(rest, max(to, 0), item)
        _ -> items
      end
    end)
  end

  defp named(titles), do: for({title, i} <- Enum.with_index(titles), do: %{id: i, title: title})

  defp list_code do
    """
    <.sortable
      :let={chapter}
      id="chapters"
      items={@chapters}
      item_label={& &1.title}
      on_move="move_chapter"
    >
      {chapter.title}
    </.sortable>\
    """
  end

  defp event_code do
    """
    def handle_event("move_chapter", %{"id" => id, "to" => to}, socket) do
      scope = socket.assigns.current_scope
      {:ok, chapters} = Book.move_chapter(scope, id, to)
      {:noreply, assign(socket, chapters: chapters)}
    end\
    """
  end

  defp photos_code do
    """
    <.sortable
      :let={photo}
      id="photos"
      items={@photos}
      item_label={& &1.title}
      on_move="move_photo"
      handle="corner"
      class="flex gap-3 overflow-x-auto"
      item_class="w-36 shrink-0 overflow-hidden p-0"
    >
      <img src={photo.src} alt="" draggable="false" class="h-24 w-full object-cover" />
      <p class="px-3 py-2">{photo.title}</p>
    </.sortable>\
    """
  end

  defp tiles_code do
    """
    <.sortable
      :let={tile}
      id="tiles"
      items={@tiles}
      item_label={& &1.title}
      on_move="move_tile"
      handle="corner"
      class="grid grid-cols-2 gap-3 sm:grid-cols-3"
    >
      <p>{tile.title}</p>
      <p>{tile.value}</p>
    </.sortable>\
    """
  end

  defp refuse_code do
    """
    def handle_event("move_page", %{"id" => id, "to" => to}, socket) do
      scope = socket.assigns.current_scope

      case Book.move_page(scope, id, to) do
        {:ok, pages} ->
          {:noreply, assign(socket, pages: pages)}

        {:error, reason} ->
          Toast.send(:error, reason)
          {:noreply, socket}
      end
    end\
    """
  end
end
