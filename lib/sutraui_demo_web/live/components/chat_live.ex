defmodule SutrauiDemoWeb.Components.ChatLive do
  use SutrauiDemoWeb, :live_view

  @answer "The last train to Kew leaves at **23:52**. After that:\n\n- The N9 bus runs all night and takes about forty minutes\n- A night tube on Fridays and Saturdays, every ten minutes\n\nIf you are coming from the river side, the stop is across the bridge, two minutes on foot."
  @asks ["When is the last train?", "How do I get there at night?"]

  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(page_title: "Chat", answer: nil, asks: @asks)
     |> assign(typing: false, error: nil, about: nil, last_from: "user", batch: 0)
     |> stream(:messages, [])
     |> stream(:team, today())
     |> allow_upload(:pictures,
       accept: ~w(.png .jpg .jpeg .webp .gif),
       max_entries: 3,
       max_file_size: 2_000_000
     )}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/chat">
      <.docs_header
        title="Chat"
        description="A conversation and the box to write in, for people or a model."
      />

      <.component_demo title="With a Model" code={model_code()}>
        <div class="flex h-120 w-full max-w-lg flex-col gap-2">
          <.chat_log nonce={@csp_nonce} id="chat" stream class="flex-1">
            <.chat_message
              :for={{id, m} <- @streams.messages}
              id={id}
              from={m.from}
              copy={m.from == "assistant" and not m.streaming and m.text}
            >
              <.response
                :if={m.from == "assistant"}
                id={"#{id}-text"}
                format="markdown"
                value={m.text}
                streaming={m.streaming}
              />
              <span :if={m.from == "user"}>{m.text}</span>
              <:actions :if={m.from == "assistant" and not m.streaming}>
                <.button
                  size="sm"
                  variant="ghost"
                  phx-click="again"
                  class="text-xs text-muted-foreground"
                >
                  <.icon name="lucide-rotate-ccw" class="size-3.5" /> Try again
                </.button>
              </:actions>
            </.chat_message>
            <:empty>
              <p>Ask about getting home.</p>
              <div class="mt-4 flex flex-wrap justify-center gap-2">
                <.button
                  :for={ask <- @asks}
                  size="sm"
                  variant="outline"
                  phx-click="send"
                  phx-value-message={ask}
                >
                  {ask}
                </.button>
              </div>
            </:empty>
            <:typing :if={@answer && @answer.text == ""}>Looking at the timetable</:typing>
          </.chat_log>
          <.chat_composer
            nonce={@csp_nonce}
            id="composer"
            chat="chat"
            phx-submit="send"
            busy={@answer != nil}
            on_stop="stop"
          />
        </div>
      </.component_demo>
      <.list>
        <.list_item>
          It follows the newest message. Scroll up while it writes and it leaves you there, with a
          button back.
        </.list_item>
        <.list_item>
          Enter sends, Shift+Enter starts a line. On a phone Enter is a new line.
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
        <.inline_code>from="user"</.inline_code>
        is you; anyone else gets a name, a time and an avatar. Scroll to the top for yesterday, send
        a picture, reply to Asha, or try the message that did not go.
      </.prose>

      <.component_demo title="People" code={people_code()}>
        <div class="flex h-120 w-full max-w-lg flex-col gap-2">
          <.chat_log
            nonce={@csp_nonce}
            id="team"
            stream
            on_older={@batch < 2 && "older"}
            class="flex-1"
          >
            <%= for {id, m} <- @streams.team do %>
              <.chat_divider :if={m[:day]} id={id}>{m.day}</.chat_divider>
              <.chat_message
                :if={!m[:day]}
                id={id}
                from={m.from}
                name={m.from == "asha" && "Asha Rao"}
                time={m.from == "asha" && m.time}
                joined={m.joined}
                state={m.state}
                on_retry="retry"
              >
                <:avatar :if={m.from == "asha"}><.avatar initials="AR" size="sm" /></:avatar>
                <:quote :if={m.quote}>{m.quote}</:quote>
                <img :for={src <- m.pictures} src={src} alt="A picture you sent" class="mb-1" />
                {m.text}
                <span :if={m.edited} class="ml-1 text-xs text-muted-foreground">edited</span>
                <:actions :if={m.state == nil}>
                  <.button
                    size="sm"
                    variant="ghost"
                    phx-click="about"
                    phx-value-do={if m.from == "user", do: "edit", else: "reply"}
                    phx-value-id={m.id}
                    phx-value-text={m.text}
                    phx-value-joined={to_string(m.joined)}
                    class="text-xs text-muted-foreground"
                  >
                    {if m.from == "user", do: "Edit", else: "Reply"}
                  </.button>
                </:actions>
              </.chat_message>
            <% end %>
            <:typing :if={@typing}>Asha is typing</:typing>
          </.chat_log>
          <.chat_composer
            nonce={@csp_nonce}
            id="team-composer"
            chat="team"
            phx-submit="write"
            phx-change="writing"
            upload={@uploads.pictures}
            error={@error}
            value={@about && @about["do"] == "edit" && @about["text"]}
            placeholder="Message Asha"
          >
            <:context :if={@about} on_close="stop-about">
              {if @about["do"] == "edit", do: "Editing", else: "Replying to Asha"}: {@about["text"]}
            </:context>
          </.chat_composer>
        </div>
      </.component_demo>
      <.list>
        <.list_item>
          The words stay in the box until your server has taken them. Set
          <.inline_code>error</.inline_code>
          to refuse: here, over 200 characters.
        </.list_item>
        <.list_item>
          Files can be picked, dropped on the box or pasted. They are an ordinary <.inline_code>allow_upload</.inline_code>; see
          <.text_link navigate="/docs/components/file-upload" label="File Upload" /> for the handlers.
        </.list_item>
        <.list_item>
          Reply and Edit are two slots:
          <.inline_code>:quote</.inline_code>
          in the message,
          <.inline_code>:context</.inline_code>
          over the box.
        </.list_item>
        <.list_item>
          <.inline_code>joined</.inline_code>
          is for the second message in a row from one person.
        </.list_item>
      </.list>

      <.section_heading id="panel">In a Side Panel</.section_heading>
      <.prose>
        The chat fills what it is in, and goes by that width, not the screen's. Drag the corner of
        this one.
      </.prose>

      <.component_demo title="Side Panel" code={panel_code()}>
        <aside class="flex h-96 w-72 max-w-full min-w-52 resize flex-col gap-2 overflow-hidden rounded-xl border bg-card p-3">
          <.chat_log nonce={@csp_nonce} id="panel-chat">
            <.chat_message from="user">Which orders are late?</.chat_message>
            <.chat_message from="assistant">
              <.response format="markdown" value={panel_answer()} />
            </.chat_message>
          </.chat_log>
          <.chat_composer nonce={@csp_nonce} id="panel-composer" chat="panel-chat" phx-submit="panel">
            <:context>About this page: Orders</:context>
          </.chat_composer>
        </aside>
      </.component_demo>

      <.section_heading id="older">Older Messages</.section_heading>
      <.prose>
        <.inline_code>on_older</.inline_code>
        asks near the top, and what you are reading does not move when they come.
      </.prose>
      <.code_block language="elixir" code={older_code()} />
    </Layouts.docs>
    """
  end

  # ── with a model ────────────────────────────────────────────────────────

  def handle_event("send", %{"message" => text}, socket) do
    {:noreply, socket |> say("user", text) |> answer()}
  end

  def handle_event("again", _params, socket), do: {:noreply, answer(socket)}

  def handle_event("stop", _params, socket), do: {:noreply, finish(socket)}

  # ── between people ──────────────────────────────────────────────────────

  def handle_event("writing", _params, socket), do: {:noreply, assign(socket, error: nil)}

  def handle_event("about", params, socket), do: {:noreply, assign(socket, about: params)}

  def handle_event("stop-about", _params, socket), do: {:noreply, assign(socket, about: nil)}

  def handle_event("panel", _params, socket), do: {:noreply, socket}

  def handle_event("cancel-upload", %{"ref" => ref}, socket),
    do: {:noreply, cancel_upload(socket, :pictures, ref)}

  def handle_event("write", %{"message" => text}, socket) when byte_size(text) > 200,
    do: {:noreply, assign(socket, error: "Keep it under 200 characters.")}

  def handle_event(
        "write",
        %{"message" => text},
        %{assigns: %{about: %{"do" => "edit"}}} = socket
      ) do
    about = socket.assigns.about
    joined = about["joined"] == "true"
    message = person("user", text, id: about["id"], joined: joined, edited: true)
    {:noreply, socket |> assign(error: nil, about: nil) |> stream_insert(:team, message)}
  end

  def handle_event("write", %{"message" => text}, socket) do
    pictures =
      consume_uploaded_entries(socket, :pictures, fn %{path: path}, entry ->
        {:ok, "data:#{entry.client_type};base64,#{Base.encode64(File.read!(path))}"}
      end)

    message =
      person("user", text,
        joined: socket.assigns.last_from == "user",
        state: "sending",
        pictures: pictures,
        quote: socket.assigns.about["text"]
      )

    Process.send_after(self(), {:sent, message}, 700)

    {:noreply,
     socket
     |> assign(error: nil, about: nil, last_from: "user")
     |> stream_insert(:team, message)}
  end

  def handle_event("retry", %{"id" => "team-failed"}, socket) do
    message = %{failed() | state: "sending"}
    Process.send_after(self(), {:sent, message}, 700)
    {:noreply, stream_insert(socket, :team, message)}
  end

  def handle_event("older", _params, socket) do
    # A database would take a moment too.
    Process.sleep(500)
    batch = socket.assigns.batch + 1

    {:noreply,
     socket
     |> assign(batch: batch)
     |> stream(:team, batch |> older() |> Enum.reverse(), at: 0)}
  end

  def handle_info({:words, id, [word | rest]}, %{assigns: %{answer: %{id: id} = answer}} = socket) do
    answer = %{answer | text: answer.text <> word}
    socket = if answer.text == word, do: stream_insert(socket, :messages, answer), else: socket
    socket = socket |> assign(answer: answer) |> stream_insert(:messages, answer)

    if rest == [] do
      {:noreply, finish(socket)}
    else
      Process.send_after(self(), {:words, id, rest}, 60)
      {:noreply, socket}
    end
  end

  def handle_info({:words, _stopped, _rest}, socket), do: {:noreply, socket}

  def handle_info({:sent, message}, socket) do
    Process.send_after(self(), :typing, 600)
    {:noreply, stream_insert(socket, :team, %{message | state: nil})}
  end

  def handle_info(:typing, socket) do
    Process.send_after(self(), :reply, 1800)
    {:noreply, assign(socket, typing: true)}
  end

  def handle_info(:reply, socket) do
    reply = person("asha", "Got it, thank you.", joined: socket.assigns.last_from == "asha")

    {:noreply, socket |> assign(typing: false, last_from: "asha") |> stream_insert(:team, reply)}
  end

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
    Process.send_after(self(), {:words, answer.id, words}, 1200)
    assign(socket, answer: answer)
  end

  defp answer(socket), do: socket

  defp finish(%{assigns: %{answer: nil}} = socket), do: socket
  defp finish(%{assigns: %{answer: %{text: ""}}} = socket), do: assign(socket, answer: nil)

  defp finish(socket) do
    socket
    |> stream_insert(:messages, %{socket.assigns.answer | streaming: false})
    |> assign(answer: nil)
  end

  defp person(from, text, opts) do
    %{
      id: opts[:id] || System.unique_integer([:positive]),
      from: from,
      text: text,
      time: opts[:time] || "now",
      joined: opts[:joined] || false,
      state: opts[:state],
      pictures: opts[:pictures] || [],
      quote: opts[:quote],
      edited: opts[:edited] || false
    }
  end

  defp failed,
    do: person("user", "Sending the new ones now.", id: "failed", joined: true, state: "failed")

  defp today do
    [
      %{id: "today", day: "Today"},
      person("asha", "The invoices are out.", id: "t1", time: "09:12"),
      person("asha", "Two came back with the wrong address, Kew and Barnes.",
        id: "t2",
        joined: true
      ),
      person("user", "I will fix those today.", id: "t3"),
      failed()
    ]
  end

  defp older(1) do
    [
      %{id: "yesterday", day: "Yesterday"},
      person("user", "Is the March batch ready?", id: "y1"),
      person("asha", "Nearly. I am waiting for three totals from the shop.",
        id: "y2",
        time: "15:40"
      ),
      person("asha", "They close at six, so you may get it tonight.", id: "y3", joined: true),
      person("user", "Tomorrow is fine.", id: "y4"),
      person("asha", "Then tomorrow morning it is.", id: "y5", time: "15:52")
    ]
  end

  defp older(2) do
    [
      %{id: "monday", day: "Monday"},
      person("asha", "Welcome to the new place. The old thread is in the archive.",
        id: "m1",
        time: "10:02"
      ),
      person("user", "Much nicer. Can everyone see this?", id: "m2"),
      person("asha", "Only the two of us, until we add someone.", id: "m3", time: "10:05"),
      person("user", "Good.", id: "m4")
    ]
  end

  defp panel_answer do
    """
    Two are late:

    | Order | Days |
    |---|--:|
    | Field Notes | 3 |
    | A Small Atlas | 1 |

    Both wait for **red thread**.
    """
  end

  defp panel_code do
    """
    <aside class="flex h-full w-72 flex-col gap-2 p-3">
      <.chat_log id="panel-chat">…</.chat_log>
      <.chat_composer id="panel-composer" chat="panel-chat" phx-submit="ask">
        <:context>About this page: Orders</:context>
      </.chat_composer>
    </aside>\
    """
  end

  defp model_code do
    """
    <.chat_log id="chat" stream class="flex-1">
      <.chat_message :for={{id, m} <- @streams.messages} id={id} from={m.role} copy={m.done? && m.text}>
        <.response format="markdown" value={m.text} streaming={!m.done?} />
        <:actions :if={m.done?}>
          <.button size="sm" variant="ghost" phx-click="again">Try again</.button>
        </:actions>
      </.chat_message>
      <:empty>Ask about getting home.</:empty>
      <:typing :if={@thinking?}>Looking at the timetable</:typing>
    </.chat_log>
    <.chat_composer id="composer" phx-submit="send" busy={@busy?} on_stop="stop" />\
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
    <.chat_log id="team" stream on_older={@more? && "older"} class="flex-1">
      <.chat_message
        :for={{id, m} <- @streams.messages}
        id={id}
        from={if m.author_id == @me.id, do: "user", else: "other"}
        name={m.author.name}
        time={m.time}
        state={m.state}
        on_retry="retry"
      >
        <:avatar><.avatar initials={m.author.initials} size="sm" /></:avatar>
        <:quote :if={m.reply_to}>{m.reply_to.text}</:quote>
        {m.text}
        <:actions><.button size="sm" phx-click="reply" phx-value-id={m.id}>Reply</.button></:actions>
      </.chat_message>
      <:typing :if={@typing}>{@typing} is typing</:typing>
    </.chat_log>
    <.chat_composer
      id="write"
      phx-submit="send"
      phx-change="writing"
      upload={@uploads.pictures}
      error={@error}
    >
      <:context :if={@reply_to} on_close="stop-reply">{@reply_to.text}</:context>
    </.chat_composer>\
    """
  end

  defp older_code do
    """
    def handle_event("older", _params, socket) do
      older = Chat.before(socket.assigns.oldest, 30)

      {:noreply,
       socket
       |> assign(oldest: List.first(older), more?: length(older) == 30)
       |> stream(:messages, Enum.reverse(older), at: 0)}
    end\
    """
  end
end
