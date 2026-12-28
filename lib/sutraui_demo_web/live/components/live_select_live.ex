defmodule SutrauiDemoWeb.Components.LiveSelectLive do
  use SutrauiDemoWeb, :live_view

  @countries [
    {"Australia", "au"},
    {"Canada", "ca"},
    {"France", "fr"},
    {"Germany", "de"},
    {"India", "in"},
    {"Japan", "jp"},
    {"Mexico", "mx"},
    {"Spain", "es"}
  ]

  @tags [
    {"Ecto", "ecto"},
    {"Elixir", "elixir"},
    {"LiveView", "liveview"},
    {"Phoenix", "phoenix"},
    {"PostgreSQL", "postgres"},
    {"Tailwind CSS", "tailwind"}
  ]

  def mount(_params, _session, socket) do
    {:ok,
     assign(socket,
       page_title: "Live Select",
       countries: @countries,
       tags: @tags,
       form: to_form(%{"country" => "ca", "tags" => ["elixir"], "invite" => []}, as: :profile)
     )}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/live-select">
      <.docs_header title="Live Select" description="Search on your server, then pick one or many." />
      <.prose>
        For a list that is already on the page,
        <.text_link navigate="/docs/components/select" label="Select" /> with
        <.inline_code>searchable</.inline_code>
        needs no server code.
      </.prose>

      <.component_demo title="One" code={one_code()}>
        <.form for={@form} id="one-form" phx-change="validate" class="w-full max-w-sm">
          <.live_component
            nonce={@csp_nonce}
            module={SutraUI.LiveSelect}
            id="country"
            field={@form[:country]}
            label="Country"
            placeholder="Search countries"
            options={@countries}
            allow_clear
          />
        </.form>
      </.component_demo>

      <.section_heading id="search">Searching</.section_heading>
      <.prose>
        Typing sends
        <.inline_code>live_select_change</.inline_code>
        to your LiveView. Answer with the options that match.
      </.prose>
      <.code_block language="elixir" code={search_code()} />

      <.section_heading id="many">Many</.section_heading>
      <.prose>
        <.inline_code>mode=&lbrace;:tags&rbrace;</.inline_code>
        closes the list after each pick;
        <.inline_code>mode=&lbrace;:quick_tags&rbrace;</.inline_code>
        keeps it open and unpicks on a second click.
        <.inline_code>max_selectable</.inline_code>
        sets a limit.
      </.prose>

      <.component_demo title="Many" code={many_code()}>
        <.form for={@form} id="many-form" phx-change="validate" class="w-full max-w-sm">
          <.live_component
            nonce={@csp_nonce}
            module={SutraUI.LiveSelect}
            id="tags"
            field={@form[:tags]}
            mode={:quick_tags}
            max_selectable={3}
            label="Skills"
            description="Up to three."
            placeholder="Add a skill"
            options={@tags}
          />
        </.form>
      </.component_demo>

      <.section_heading id="own">New Values</.section_heading>
      <.prose>
        With <.inline_code>user_defined_options</.inline_code>, Enter adds what was typed.
      </.prose>

      <.component_demo title="New Values" code={own_code()}>
        <.form for={@form} id="own-form" phx-change="validate" class="w-full max-w-sm">
          <.live_component
            nonce={@csp_nonce}
            module={SutraUI.LiveSelect}
            id="invite"
            field={@form[:invite]}
            mode={:tags}
            user_defined_options
            label="Invite"
            placeholder="Type an email and press Enter"
          />
        </.form>
      </.component_demo>

      <.section_heading id="params">Reading the Values</.section_heading>
      <.prose>
        Values arrive wrapped, so read them with <.inline_code>decode/1</.inline_code>.
      </.prose>
      <.code_block language="elixir" code={params_code()} />

      <.section_heading id="set">Setting It Yourself</.section_heading>
      <.code_block language="elixir" code={set_code()} />

      <.section_heading id="options">Your Own Options</.section_heading>
      <.prose>
        The
        <.inline_code>:option</.inline_code>
        and
        <.inline_code>:tag</.inline_code>
        slots draw each one. An option may carry <.inline_code>disabled</.inline_code>,
        <.inline_code>tag_label</.inline_code>
        and
        <.inline_code>sticky</.inline_code>
        (it cannot be removed).
      </.prose>
      <.code_block language="heex" code={option_code()} />
    </Layouts.docs>
    """
  end

  def handle_event("live_select_change", %{"id" => id, "text" => text}, socket) do
    options = %{"country" => @countries, "tags" => @tags}[id] || []
    text = String.downcase(text)
    options = Enum.filter(options, fn {label, _value} -> String.downcase(label) =~ text end)
    send_update(SutraUI.LiveSelect, id: id, options: options)
    {:noreply, socket}
  end

  def handle_event("validate", _params, socket), do: {:noreply, socket}

  defp one_code do
    """
    <.live_component
      module={SutraUI.LiveSelect}
      id="country"
      field={@form[:country]}
      label="Country"
      placeholder="Search countries"
      options={@countries}
      allow_clear
    />\
    """
  end

  defp search_code do
    """
    def handle_event("live_select_change", %{"id" => id, "text" => text}, socket) do
      options = for c <- Geo.search_countries(text), do: {c.name, c.code}
      send_update(SutraUI.LiveSelect, id: id, options: options)
      {:noreply, socket}
    end\
    """
  end

  defp many_code do
    """
    <.live_component
      module={SutraUI.LiveSelect}
      id="tags"
      field={@form[:tags]}
      mode={:quick_tags}
      max_selectable={3}
      label="Skills"
      options={@tags}
    />\
    """
  end

  defp own_code do
    """
    <.live_component
      module={SutraUI.LiveSelect}
      id="invite"
      field={@form[:invite]}
      mode={:tags}
      user_defined_options
      label="Invite"
    />\
    """
  end

  defp params_code do
    """
    def handle_event("save", %{"profile" => params}, socket) do
      country = SutraUI.LiveSelect.decode(params["country"])  # "ca"
      tags = SutraUI.LiveSelect.decode(params["tags"])        # ["elixir", "phoenix"]
      # ...
    end\
    """
  end

  defp set_code do
    """
    # as if the person had picked it: the form hears of it
    send_update(SutraUI.LiveSelect, id: "country", reset_value: "ca")

    # only on the screen, for example from the URL
    send_update(SutraUI.LiveSelect, id: "country", restore_selection: "ca")\
    """
  end

  defp option_code do
    """
    <.live_component module={SutraUI.LiveSelect} id="owner" field={@form[:owner]}>
      <:option :let={option}>
        <.avatar initials={String.first(option.label)} size="sm" /> {option.label}
      </:option>
    </.live_component>\
    """
  end
end
