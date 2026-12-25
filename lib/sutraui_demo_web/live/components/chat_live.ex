defmodule SutrauiDemoWeb.Components.ChatLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, socket |> assign(page_title: "Chat", answer: nil) |> stream(:messages, [])}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/chat">
      <.docs_header
        title="Chat"
        description="A conversation and the box to write in, for people or a model."
      />

      <.component_demo title="With a Model" code={chat_code()}>
        <div class="flex h-112 w-full max-w-lg flex-col gap-2">
          <.chat_log id="chat" stream class="flex-1">
            <.chat_message :for={{id, m} <- @streams.messages} id={id} from={m.from}>
              <.response id={"#{id}-text"} value={m.text} streaming={m.streaming} reveal="word" />
              <:actions :if={m.from == "assistant" and not m.streaming}>
                <.button size="sm" variant="ghost" phx-click="again" class="text-muted-foreground">
                  <.icon name="lucide-rotate-ccw" class="size-3.5" /> Try again
                </.button>
              </:actions>
            </.chat_message>
            <:empty>Ask about the last train, or anything else.</:empty>
          </.chat_log>
          <.chat_composer id="composer" phx-submit="send" busy={@answer != nil} on_stop="stop" />
        </div>
      </.component_demo>
      <.list>
        <.list_item>
          It stays at the newest message while text arrives. Scroll up and it leaves you there, with a button back.
        </.list_item>
        <.list_item>
          Enter sends and Shift+Enter starts a line. On a phone Enter is a new line. The box empties by itself.
        </.list_item>
        <.list_item>
          Give
          <.inline_code>chat_log</.inline_code>
          a height, or
          <.inline_code>flex-1</.inline_code>
          in a column that has one.
        </.list_item>
      </.list>

      <.section_heading id="server">The Server</.section_heading>
      <.code_block language="elixir" code={server_code()} />

      <.section_heading id="people">Between People</.section_heading>
      <.prose>
        <.inline_code>from=&quot;user&quot;</.inline_code>
        is you. For anyone else give a <.inline_code>name</.inline_code>, a
        <.inline_code>time</.inline_code>
        and an <.inline_code>:avatar</.inline_code>.
      </.prose>

      <.component_demo title="People" code={people_code()}>
        <div class="w-full max-w-lg">
          <.chat_message from="asha" name="Asha Rao" time="09:12">
            <:avatar><.avatar initials="AR" size="sm" /></:avatar>
            The invoices are out. Two came back with the wrong address.
          </.chat_message>
          <.chat_message from="user" class="mt-6">I will fix those today.</.chat_message>
        </div>
      </.component_demo>
    </Layouts.docs>
    """
  end

  @answer "The last train to Kew leaves at 23:52. After that the N9 bus takes about forty minutes and runs all night. If you are coming from the river side, the stop is across the bridge, two minutes on foot."

  def handle_event("send", %{"message" => text}, socket) do
    {:noreply, socket |> say("user", text) |> answer()}
  end

  def handle_event("again", _params, socket), do: {:noreply, answer(socket)}

  def handle_event("stop", _params, socket), do: {:noreply, finish(socket)}

  def handle_info({:words, id, [word | rest]}, %{assigns: %{answer: %{id: id} = answer}} = socket) do
    answer = %{answer | text: answer.text <> word}
    socket = socket |> assign(answer: answer) |> stream_insert(:messages, answer)

    if rest == [] do
      {:noreply, finish(socket)}
    else
      Process.send_after(self(), {:words, id, rest}, 90)
      {:noreply, socket}
    end
  end

  def handle_info({:words, _stopped, _rest}, socket), do: {:noreply, socket}

  defp say(socket, from, text) do
    message = %{id: System.unique_integer([:positive]), from: from, text: text, streaming: false}
    stream_insert(socket, :messages, message)
  end

  defp answer(%{assigns: %{answer: nil}} = socket) do
    answer = %{
      id: System.unique_integer([:positive]),
      from: "assistant",
      text: "",
      streaming: true
    }

    words = Regex.scan(~r/\S+\s*/, @answer) |> List.flatten()
    Process.send_after(self(), {:words, answer.id, words}, 500)
    socket |> assign(answer: answer) |> stream_insert(:messages, answer)
  end

  defp answer(socket), do: socket

  defp finish(%{assigns: %{answer: nil}} = socket), do: socket

  defp finish(socket) do
    socket
    |> stream_insert(:messages, %{socket.assigns.answer | streaming: false})
    |> assign(answer: nil)
  end

  defp chat_code do
    """
    <.chat_log id="chat" stream class="flex-1">
      <.chat_message :for={{id, m} <- @streams.messages} id={id} from={m.from}>
        <.response id={id <> "-text"} value={m.text} streaming={m.streaming} reveal="word" />
      </.chat_message>
      <:empty>Ask about the last train, or anything else.</:empty>
    </.chat_log>
    <.chat_composer id="composer" phx-submit="send" busy={@busy} on_stop="stop" />\
    """
  end

  defp server_code do
    """
    def handle_event("send", %{"message" => text}, socket) do
      {:noreply, stream_insert(socket, :messages, Chat.create_message!(text))}
    end

    # each time more of the answer arrives, insert the same message again
    def handle_info({:chunk, message}, socket) do
      {:noreply, stream_insert(socket, :messages, message)}
    end\
    """
  end

  defp people_code do
    """
    <.chat_message from="asha" name="Asha Rao" time="09:12">
      <:avatar><.avatar initials="AR" size="sm" /></:avatar>
      The invoices are out.
    </.chat_message>
    <.chat_message from="user">I will fix those today.</.chat_message>\
    """
  end
end
