defmodule SutrauiDemoWeb.Components.ResponseLive do
  use SutrauiDemoWeb, :live_view

  alias SutrauiDemoWeb.DemoPlayer

  @stream_chunks [
    "Yes. Trains run every twenty minutes until midnight, ",
    "and the last one that stops at Kew leaves at 23:52. ",
    "After that, the N9 bus takes about forty minutes."
  ]

  @markdown_response """
  Two things slow this page down:

  1. **The count query** reads every row. Drop the total and ask for one row more instead.
  2. The list loads each author **one at a time**.

  ```elixir
  Repo.all(from p in Post, limit: 21, preload: :author)
  ```

  With both changes the page needs two queries instead of twenty-three.
  """

  @markdown_words Regex.scan(~r/\S+\s*/, @markdown_response) |> List.flatten()

  @demos %{stream: @stream_chunks, reveal: @stream_chunks, markdown: @markdown_words}

  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(page_title: "Response")
     |> DemoPlayer.init(
       stream: {length(@stream_chunks), 550},
       reveal: {length(@stream_chunks), 550},
       markdown: {length(@markdown_words), 90}
     )}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/response">
      <.docs_header
        title="Response"
        description="What a model answers, as text or Markdown, while it is still being written."
      />

      <.component_demo title="Streaming Text" code={streaming_code()}>
        <.play_in_view demo={:stream} class="max-w-lg">
          <p class="justify-self-end rounded-2xl rounded-br-md bg-muted px-4 py-2 text-sm">
            Can I still get to Kew tonight?
          </p>
          <div class="min-h-18 sm:min-h-12">
            <.response
              id="response-stream"
              value={text(@play, :stream)}
              streaming={streaming?(@play, :stream)}
              reveal="word"
            />
          </div>
        </.play_in_view>
      </.component_demo>

      <.section_heading id="reveal">Reveal Styles</.section_heading>
      <.prose>
        <.inline_code>reveal</.inline_code>
        chooses how new text appears: as it arrives, or smoothed by word or by letter.
      </.prose>

      <.component_demo title="Reveal Styles" code={reveal_code()}>
        <.play_in_view demo={:reveal} class="max-w-lg">
          <div class="min-h-24 sm:min-h-17">
            <p class="mb-1 text-xs font-medium text-muted-foreground">Chunk</p>
            <.response
              id="response-chunk"
              value={text(@play, :reveal)}
              streaming={streaming?(@play, :reveal)}
            />
          </div>
          <div class="min-h-24 sm:min-h-17">
            <p class="mb-1 text-xs font-medium text-muted-foreground">Word</p>
            <.response
              id="response-word"
              value={text(@play, :reveal)}
              streaming={streaming?(@play, :reveal)}
              reveal="word"
            />
          </div>
          <div class="min-h-24 sm:min-h-17">
            <p class="mb-1 text-xs font-medium text-muted-foreground">Character</p>
            <.response
              id="response-character"
              value={text(@play, :reveal)}
              streaming={streaming?(@play, :reveal)}
              reveal="character"
            />
          </div>
        </.play_in_view>
      </.component_demo>

      <.section_heading id="markdown">Markdown</.section_heading>
      <.prose>
        Set
        <.inline_code>format="markdown"</.inline_code>
        for Markdown. Half-written Markdown stays valid while it streams, and the HTML is sanitized.
      </.prose>

      <.component_demo title="Markdown" code={markdown_code()}>
        <.play_in_view demo={:markdown} class="max-w-lg">
          <p class="justify-self-end rounded-2xl rounded-br-md bg-muted px-4 py-2 text-sm">
            Why is the posts page slow?
          </p>
          <div class="min-h-72 sm:min-h-54">
            <.response
              id="response-markdown"
              value={text(@play, :markdown)}
              format="markdown"
              streaming={streaming?(@play, :markdown)}
            />
          </div>
        </.play_in_view>
      </.component_demo>
    </Layouts.docs>
    """
  end

  defp text(play, demo),
    do: @demos |> Map.fetch!(demo) |> Enum.take(DemoPlayer.step(play, demo)) |> Enum.join()

  defp streaming?(play, demo), do: not DemoPlayer.done?(play, demo)

  defp streaming_code do
    """
    <.response
      id="response-stream"
      value={@answer}
      streaming={@streaming}
      reveal="word"
    />\
    """
  end

  defp reveal_code do
    """
    <.response value={@answer} streaming={@streaming} />
    <.response id="response-word" value={@answer} streaming={@streaming} reveal="word" />
    <.response id="response-character" value={@answer} streaming={@streaming} reveal="character" />\
    """
  end

  defp markdown_code do
    """
    <.response
      id="response-markdown"
      value={@answer}
      format="markdown"
      streaming={@streaming}
    />\
    """
  end
end
