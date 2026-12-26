defmodule SutrauiDemoWeb.LandingLive do
  @moduledoc """
  The front page. It opens on a small app that works, a bookbinder's order desk, made of the
  library's own components; a switch writes each one's name on it.
  """
  use SutrauiDemoWeb, :live_view

  alias SutraUI.Toast

  @stages ~w(Printing Sewing Binding Ready)
  @themes ~w(neutral blue green rose orange violet)

  @rules [
    {"The server decides. The browser does not wait.",
     "Menus, tabs and dialogs open at once. What is true stays in your LiveView, and an update never closes what someone has open."},
    {"Nothing typed is lost.",
     "A form asks before it is left, a refused save goes to its first mistake, and a chat message stays in the box until your server has it."},
    {"Every part works without a mouse.",
     "Arrow keys, Tab and Escape do what people expect, the focus goes back to where it came from, and a screen reader hears a name for everything."},
    {"The colours are yours.",
     "Components read a handful of CSS variables, in light and in dark. Change them here:"},
    {"Nothing comes from npm.",
     "The JavaScript is inside the library, next to the component it belongs to, and works under a strict Content Security Policy."}
  ]

  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(page_title: "Phoenix LiveView components", filter: "all", rules: @rules)
     |> assign(themes: @themes, stages: @stages, orders: orders(), removed: nil)
     |> open(1)}
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <section class="mx-auto max-w-6xl px-4 pt-14 sm:px-6 md:pt-24">
        <div class="grid items-end gap-x-12 gap-y-8 lg:grid-cols-[minmax(0,1fr)_21rem]">
          <h1 class="land-title">Finished screens, in plain Phoenix.</h1>
          <div class="lg:pb-3">
            <p class="land-text">
              Components for LiveView: forms, dates, menus, dialogs, chat. One dependency, and it
              takes on your colours.
            </p>
            <div class="mt-6 flex flex-wrap gap-3">
              <.button navigate="/docs/installation">Install it</.button>
              <.button variant="outline" navigate="/docs/components">See the components</.button>
            </div>
          </div>
        </div>
      </section>

      <section class="mx-auto max-w-6xl px-4 pt-12 sm:px-6 md:pt-20">
        <div class="mb-4 flex flex-wrap items-center justify-between gap-x-6 gap-y-2 text-sm">
          <p class="text-muted-foreground">This one works. Go on, change an order.</p>
          <label class="flex cursor-pointer items-center gap-2.5">
            <.switch
              id="names"
              name="names"
              phx-click={JS.toggle_attribute({"data-names", "on"}, to: "#desk")}
            /> Show what it is made of
          </label>
        </div>
        <.desk {assigns} />
      </section>

      <section class="mx-auto grid max-w-6xl gap-x-16 gap-y-8 px-4 pt-20 sm:px-6 md:pt-32 lg:grid-cols-[21rem_minmax(0,1fr)]">
        <div>
          <h2 class="land-heading">All the code of that form</h2>
          <p class="land-text mt-5">
            Labels, help and errors come from the form's fields, as in the form Phoenix gives you.
            The list, the calendar and the switch post ordinary values to your <.inline_code>phx-change</.inline_code>.
          </p>
          <p class="land-text mt-4">
            <.link navigate="/docs/components/input" class="text-link">Read about inputs</.link>
          </p>
        </div>
        <div class="min-w-0"><.code_block language="heex" code={form_code()} /></div>
      </section>

      <section class="mx-auto max-w-6xl px-4 pt-20 sm:px-6 md:pt-32">
        <h2 class="land-heading">The rules it keeps</h2>
        <p class="land-text mt-5 max-w-xl">
          <i lang="sa-Latn">Sūtra</i>
          is Sanskrit for a thread, and for a rule short enough to remember.
        </p>
        <dl class="mt-10 md:mt-14">
          <div :for={{rule, why} <- @rules} class="land-rule">
            <dt>{rule}</dt>
            <dd>
              {why}
              <div
                :if={rule =~ "colours"}
                class="mt-4 flex flex-wrap gap-2"
                role="group"
                aria-label="Colours of this page"
              >
                <.button
                  :for={theme <- @themes}
                  size="sm"
                  variant="outline"
                  phx-click={JS.dispatch("phx:set-color-theme", detail: %{theme: theme})}
                >
                  <span class="land-swatch" data-swatch={theme}></span>{String.capitalize(theme)}
                </.button>
              </div>
            </dd>
          </div>
        </dl>
      </section>

      <section class="mx-auto max-w-6xl px-4 pt-20 sm:px-6 md:pt-32">
        <h2 class="land-heading">Index</h2>
        <div class="land-index mt-10">
          <div :for={section <- index()} class="mb-9 break-inside-avoid">
            <h3 class="mb-2 text-sm text-muted-foreground">{section.group}</h3>
            <ul>
              <li :for={item <- section.items}>
                <a
                  :if={item[:external]}
                  href={item.href}
                  target="_blank"
                  rel="noopener"
                  class="land-entry"
                >
                  {item.label} <Layouts.live_demo_badge class="ml-1.5" />
                </a>
                <.link :if={!item[:external]} navigate={item.href} class="land-entry">
                  {item.label}<span :if={item[:marker]} class="land-new">new</span>
                </.link>
              </li>
            </ul>
          </div>
        </div>
      </section>

      <section class="mx-auto max-w-6xl px-4 pt-14 pb-24 sm:px-6 md:pt-24 md:pb-36">
        <h2 class="land-heading">Install it</h2>
        <ol class="mt-10 grid gap-8 lg:grid-cols-3">
          <li :for={{step, language, code} <- steps()} class="min-w-0">
            <p class="land-text mb-3">{step}</p>
            <.code_block language={language} code={code} />
          </li>
        </ol>
        <p class="land-text mt-8">
          The installer adds the styles, the hooks and the import.
          <.link navigate="/docs/installation" class="text-link">What it changes</.link>
        </p>
      </section>

      <footer class="site-footer py-10">
        <div class="mx-auto flex max-w-6xl flex-wrap items-baseline justify-between gap-x-8 gap-y-4 px-4 sm:px-6">
          <p>
            <span class="site-logo">Sutra UI</span>
            <span class="ml-1 text-sm text-muted-foreground">
              by <a href="https://github.com/gurujada" class="text-link">Gurujada</a>
            </span>
          </p>
          <nav class="flex flex-wrap gap-x-6 gap-y-2" aria-label="Footer">
            <.link navigate="/docs" class="footer-link">Documentation</.link>
            <.link navigate="/docs/components" class="footer-link">Components</.link>
            <a href="https://hex.pm/packages/sutra_ui" class="footer-link">Hex</a>
            <a href="https://github.com/gurujada/sutra_ui" class="footer-link">GitHub</a>
          </nav>
        </div>
      </footer>
      <.confirm_host />
    </Layouts.app>
    """
  end

  # ── The order desk ──────────────────────────────────────────────────────

  defp desk(assigns) do
    assigns = assign(assigns, :shown, shown(assigns.orders, assigns.filter))

    ~H"""
    <div id="desk" class="desk">
      <div class="desk-list">
        <div class="flex items-center justify-between gap-4 px-4 pt-4 pb-3 sm:px-5">
          <p class="font-medium">Orders</p>
          <.named tag="filter_tabs" path="tabs">
            <.filter_tabs id="desk-filter" label="Orders">
              <:item
                :for={{key, label} <- [{"all", "All"}, {"open", "In work"}, {"ready", "Ready"}]}
                label={label}
                count={length(shown(@orders, key))}
                active={@filter == key}
                click="filter"
                value={key}
              >
              </:item>
            </.filter_tabs>
          </.named>
        </div>

        <ul class="px-2 pb-3 sm:px-3">
          <li
            :for={{order, index} <- Enum.with_index(@shown)}
            id={"order-#{order.id}"}
            class="desk-order"
            data-open={order.id == @order.id}
          >
            <.named :if={index == 0} tag="avatar" start>
              <.avatar initials={order.initials} size="sm" />
            </.named>
            <.avatar :if={index != 0} initials={order.initials} size="sm" />
            <button
              type="button"
              class="desk-order-name"
              phx-click="open"
              phx-value-id={order.id}
              aria-current={order.id == @order.id && "true"}
            >
              <span class="block truncate font-medium">{order.title}</span>
              <span class="block truncate text-muted-foreground">
                {order.copies} copies for {order.customer}
              </span>
            </button>
            <.named :if={index == 0} tag="badge"><.stage stage={order.stage} /></.named>
            <.stage :if={index != 0} stage={order.stage} />
          </li>
          <li :if={@shown == []}>
            <.empty>
              <:title>Nothing here</:title>
              <:description>Every order is somewhere else.</:description>
            </.empty>
          </li>
        </ul>
      </div>

      <div class="desk-order-panel">
        <div class="flex items-start justify-between gap-3">
          <div class="min-w-0">
            <p class="desk-title">{@order.title}</p>
            <p class="mt-1 text-sm text-muted-foreground">
              {@order.copies} copies, {@order.binding}
            </p>
          </div>
          <.named tag="dropdown_menu">
            <.dropdown_menu
              id="desk-more"
              trigger_class="btn-icon-ghost"
              chevron={false}
              align="end"
            >
              <:trigger>
                <.icon name="lucide-ellipsis" class="size-4" />
                <span class="sr-only">More for this order</span>
              </:trigger>
              <.dropdown_item phx-click="copy">
                <.icon name="lucide-copy" class="size-4" /> Order again
              </.dropdown_item>
              <.dropdown_separator />
              <.dropdown_item
                phx-click="cancel"
                variant="destructive"
                disabled={length(@orders) == 1}
                data-confirm={"Cancel #{@order.title}?"}
                data-confirm-verb="Cancel order"
              >
                <.icon name="lucide-x" class="size-4" /> Cancel order
              </.dropdown_item>
            </.dropdown_menu>
          </.named>
        </div>

        <.named tag="progress" class="my-6">
          <.progress value={done(@order.stage)} size="sm" aria_label="How far the order is" />
        </.named>

        <.form for={@form} id="desk-form" phx-change="edit" phx-submit="edit">
          <div class="grid gap-x-4 sm:grid-cols-2">
            <.named tag="select">
              <.input field={@form[:stage]} type="select" label="Stage" options={@stages} />
            </.named>
            <.named tag="date_picker" path="date-picker">
              <.input field={@form[:due]} type="date" label="Promised for" />
            </.named>
          </div>
          <.named tag="input" path="input">
            <.input field={@form[:note]} label="Note for the bench" phx-debounce="300" />
          </.named>
          <.named tag="switch">
            <.input
              field={@form[:notify]}
              type="switch"
              label={"Tell #{@order.customer} when it is ready"}
            />
          </.named>
        </.form>

        <.named tag="button" class="mt-1 w-fit" start>
          <.button phx-click="ready" disabled={@order.stage == "Ready"}>
            {if @order.stage == "Ready", do: "It is ready", else: "Mark as ready"}
          </.button>
        </.named>
      </div>
    </div>
    """
  end

  attr(:tag, :string, required: true)
  attr(:start, :boolean, default: false, doc: "The name at the start of the box, not the end")
  attr(:path, :string, default: nil)
  attr(:class, :any, default: nil)
  slot(:inner_block, required: true)

  # Something on the desk with its name on it, for when the names are shown.
  defp named(assigns) do
    assigns = assign(assigns, :path, assigns.path || String.replace(assigns.tag, "_", "-"))

    ~H"""
    <div class={["named", @class]}>
      {render_slot(@inner_block)}
      <.link navigate={"/docs/components/#{@path}"} class="named-tag" data-start={@start}>{@tag}</.link>
    </div>
    """
  end

  attr(:stage, :string, required: true)

  defp stage(assigns) do
    ~H"""
    <.badge variant={if @stage == "Ready", do: "success", else: "secondary"}>{@stage}</.badge>
    """
  end

  def handle_event("filter", %{"filter" => filter}, socket),
    do: {:noreply, assign(socket, filter: filter)}

  def handle_event("open", %{"id" => id}, socket),
    do: {:noreply, open(socket, String.to_integer(id))}

  def handle_event("edit", %{"order" => params}, socket) do
    stage = if params["stage"] in @stages, do: params["stage"], else: socket.assigns.order.stage

    changes = %{
      stage: stage,
      due: params["due"],
      note: String.slice(params["note"] || "", 0, 120),
      notify: params["notify"] == "true"
    }

    {:noreply, change(socket, changes)}
  end

  def handle_event("ready", _params, socket) do
    order = socket.assigns.order
    told = if order.notify, do: "#{order.customer} has been told.", else: "Nobody has been told."

    Toast.send(:success, told,
      id: "ready",
      title: "#{order.title} is ready",
      action: %{label: "Undo", event: "undo"},
      duration: 6000
    )

    {:noreply, socket |> assign(removed: {order, :changed}) |> change(%{stage: "Ready"})}
  end

  def handle_event("copy", _params, socket) do
    %{orders: orders, order: order} = socket.assigns

    if length(orders) >= 6 do
      Toast.send(:warning, "The bench is full. Finish one first.", id: "full")
      {:noreply, socket}
    else
      id = Enum.max_by(orders, & &1.id).id + 1
      again = %{order | id: id, stage: "Printing"}
      Toast.send(:success, "Ordered again", id: "again")
      {:noreply, socket |> assign(orders: orders ++ [again], filter: "all") |> open(id)}
    end
  end

  def handle_event("cancel", _params, %{assigns: %{orders: [_only]}} = socket),
    do: {:noreply, socket}

  def handle_event("cancel", _params, socket) do
    %{orders: orders, order: order} = socket.assigns
    left = Enum.reject(orders, &(&1.id == order.id))
    Toast.send(:info, "#{order.title} is cancelled", id: "cancelled")
    {:noreply, socket |> assign(orders: left, filter: "all") |> open(hd(left).id)}
  end

  def handle_event("undo", _params, %{assigns: %{removed: {order, :changed}}} = socket) do
    orders = Enum.map(socket.assigns.orders, &if(&1.id == order.id, do: order, else: &1))
    {:noreply, socket |> assign(orders: orders, removed: nil) |> open(order.id)}
  end

  def handle_event("undo", _params, socket), do: {:noreply, socket}

  defp open(socket, id) do
    order = Enum.find(socket.assigns.orders, hd(socket.assigns.orders), &(&1.id == id))
    assign(socket, order: order, form: order_form(order))
  end

  defp change(socket, changes) do
    order = Map.merge(socket.assigns.order, changes)
    orders = Enum.map(socket.assigns.orders, &if(&1.id == order.id, do: order, else: &1))
    assign(socket, orders: orders, order: order, form: order_form(order))
  end

  defp order_form(order) do
    to_form(
      %{
        "stage" => order.stage,
        "due" => order.due,
        "note" => order.note,
        "notify" => order.notify
      },
      as: :order
    )
  end

  defp shown(orders, "ready"), do: Enum.filter(orders, &(&1.stage == "Ready"))
  defp shown(orders, "open"), do: Enum.reject(orders, &(&1.stage == "Ready"))
  defp shown(orders, _all), do: orders

  defp done(stage), do: (Enum.find_index(@stages, &(&1 == stage)) + 1) * 25

  defp orders do
    day = &(Date.utc_today() |> Date.add(&1) |> Date.to_iso8601())

    [
      order(1, "Field Notes", "Asha", "AR", 40, "sewn on tapes", "Sewing", day.(3),
        note: "Red thread, waxed",
        notify: true
      ),
      order(2, "The Seed Catalogue", "Ben", "BI", 120, "sewn and glued", "Printing", day.(9)),
      order(3, "Letters from Kew", "Carla", "CD", 12, "quarter leather", "Ready", day.(0),
        note: "Wrap in tissue"
      ),
      order(4, "A Small Atlas", "Dev", "DS", 60, "folded and sewn", "Binding", day.(5),
        notify: true
      )
    ]
  end

  defp order(id, title, customer, initials, copies, binding, stage, due, opts \\ []) do
    %{
      id: id,
      title: title,
      customer: customer,
      initials: initials,
      copies: copies,
      binding: binding,
      stage: stage,
      due: due,
      note: opts[:note] || "",
      notify: opts[:notify] || false
    }
  end

  # ── Words and code ──────────────────────────────────────────────────────

  defp index, do: Enum.reject(Layouts.nav_items(), &(&1.group == "Getting Started"))

  defp form_code do
    """
    <.form for={@form} id="order" phx-change="edit">
      <.input field={@form[:stage]} type="select" label="Stage" options={@stages} />
      <.input field={@form[:due]} type="date" label="Promised for" />
      <.input field={@form[:note]} label="Note for the bench" />
      <.input field={@form[:notify]} type="switch" label="Tell Asha when it is ready" />
    </.form>

    <.button phx-click="ready">Mark as ready</.button>\
    """
  end

  defp steps do
    [
      {"1. Add it to your dependencies.", "elixir", ~s({:sutra_ui, "~> 0.5.0"})},
      {"2. Run the installer.", "bash", "mix deps.get\nmix sutra_ui.install"},
      {"3. Write a screen.", "heex", ~s(<.button phx-click="save">\n  Save\n</.button>)}
    ]
  end
end
