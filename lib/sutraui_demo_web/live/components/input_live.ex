defmodule SutrauiDemoWeb.Components.InputLive do
  use SutrauiDemoWeb, :live_view

  @types %{
    name: :string,
    email: :string,
    password: :string,
    terms: :boolean
  }

  @default_data %{
    name: nil,
    email: nil,
    password: nil,
    terms: false
  }

  def mount(_params, _session, socket) do
    changeset = registration_changeset(@default_data, %{})
    {:ok, assign(socket, page_title: "Input", form: to_form(changeset, as: "registration"))}
  end

  def handle_event("validate", %{"registration" => params}, socket) do
    changeset =
      @default_data
      |> registration_changeset(params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, form: to_form(changeset, as: "registration"))}
  end

  def handle_event("save", %{"registration" => params}, socket) do
    changeset =
      @default_data
      |> registration_changeset(params)
      |> Map.put(:action, :validate)

    if changeset.valid? do
      {:noreply,
       socket
       |> put_flash(:info, "Registration submitted successfully!")
       |> assign(form: to_form(registration_changeset(@default_data, %{}), as: "registration"))}
    else
      {:noreply, assign(socket, form: to_form(changeset, as: "registration"))}
    end
  end

  defp registration_changeset(data, params) do
    {data, @types}
    |> Ecto.Changeset.cast(params, Map.keys(@types))
    |> Ecto.Changeset.validate_required([:name, :email, :password])
    |> Ecto.Changeset.validate_format(:email, ~r/^[^\s]+@[^\s]+\.[^\s]+$/,
      message: "must be a valid email address"
    )
    |> Ecto.Changeset.validate_length(:password, min: 8)
    |> Ecto.Changeset.validate_acceptance(:terms, message: "you must accept the terms")
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/input">
      <.docs_header
        title="Input"
        description="A form field: its label, help text, control and errors."
      />

      <.component_demo title="A Form" code={form_code()}>
        <.form
          for={@form}
          id="registration"
          phx-change="validate"
          phx-submit="save"
          class="w-full max-w-sm"
        >
          <.input field={@form[:name]} label="Name" />
          <.input field={@form[:email]} type="email" label="Email" />
          <.input
            field={@form[:password]}
            type="password"
            label="Password"
            description="At least 8 characters."
          />
          <.input field={@form[:terms]} type="checkbox" label="I agree to the terms" />
          <.button type="submit">Register</.button>
        </.form>
      </.component_demo>
      <.prose>
        An error shows once its field was used or the form was submitted.
      </.prose>

      <.section_heading id="types">Types</.section_heading>

      <.component_demo title="Types" code={types_code()}>
        <div class="w-full max-w-sm">
          <.input name="amount" type="number" label="Amount" value="12" />
          <.input name="plan" type="select" label="Plan" options={["Free", "Pro"]} value="Pro" />
          <.input name="due" type="date" label="Due" />
          <.input name="note" type="textarea" label="Note" rows="2" />
          <.input nonce={@csp_nonce} name="level" type="range" label="Level" value="30" />
          <.input name="alerts" type="switch" label="Email alerts" checked />
        </div>
      </.component_demo>
      <.list>
        <.list_item>
          <.inline_code>select</.inline_code>, <.inline_code>date</.inline_code>,
          <.inline_code>time</.inline_code>
          and
          <.inline_code>datetime-local</.inline_code>
          with a
          <.inline_code>zone</.inline_code>
          use the <.text_link navigate="/docs/components/select" label="Select" /> and
          <.text_link navigate="/docs/components/date-picker" label="Date Picker" />. Add
          <.inline_code>native</.inline_code>
          for the browser&#39;s own.
        </.list_item>
        <.list_item>
          With no <.inline_code>field</.inline_code>, pass <.inline_code>name</.inline_code>,
          <.inline_code>value</.inline_code>
          and
          <.inline_code>errors</.inline_code>
          yourself.
        </.list_item>
      </.list>

      <.section_heading id="translate">Translated Errors</.section_heading>
      <.prose>
        Name your app&#39;s <.inline_code>translate_error/1</.inline_code>, once. Phoenix generates it in <.inline_code>core_components.ex</.inline_code>; move it to a module of your own.
      </.prose>
      <.code_block language="elixir" code={translate_code()} />
    </Layouts.docs>
    """
  end

  defp form_code do
    """
    <.form for={@form} phx-change="validate" phx-submit="save">
      <.input field={@form[:name]} label="Name" />
      <.input field={@form[:email]} type="email" label="Email" />
      <.input
        field={@form[:password]}
        type="password"
        label="Password"
        description="At least 8 characters."
      />
      <.input field={@form[:terms]} type="checkbox" label="I agree to the terms" />
      <.button type="submit">Register</.button>
    </.form>\
    """
  end

  defp types_code do
    """
    <.input name="amount" type="number" label="Amount" value="12" />
    <.input name="plan" type="select" label="Plan" options={["Free", "Pro"]} value="Pro" />
    <.input name="due" type="date" label="Due" />
    <.input name="note" type="textarea" label="Note" rows="2" />
    <.input name="level" type="range" label="Level" value="30" />
    <.input name="alerts" type="switch" label="Email alerts" checked />\
    """
  end

  defp translate_code do
    """
    # config/config.exs
    config :sutra_ui, error_translator: {MyAppWeb.Errors, :translate_error}\
    """
  end
end
