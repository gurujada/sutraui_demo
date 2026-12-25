defmodule SutrauiDemoWeb.DemoPlayer do
  @moduledoc """
  Plays a page's animated examples one at a time, each when it scrolls into view.

      socket = DemoPlayer.init(socket, stream: {3, 550}, markdown: {40, 120})   # steps, ms per step

      <.play_in_view demo={:stream}>... DemoPlayer.step(@play, :stream) ...</.play_in_view>

  An example that comes into view while another plays waits its turn. One that leaves the view
  gives up its turn, or jumps to its end if it was playing. "replay" starts one at once.
  """
  import Phoenix.Component, only: [assign: 3]
  import Phoenix.LiveView, only: [attach_hook: 4]

  def init(socket, demos) do
    demos = Map.new(demos)
    steps = Map.new(demos, fn {name, _} -> {name, 0} end)

    socket
    |> assign(:play, %{demos: demos, steps: steps, running: nil, queue: []})
    |> attach_hook(:demo_player, :handle_event, &event/3)
    |> attach_hook(:demo_player, :handle_info, &info/2)
  end

  def step(play, demo), do: play.steps[demo]
  def done?(play, demo), do: play.steps[demo] >= elem(play.demos[demo], 0)

  defp event("play_demo", %{"demo" => name}, socket) do
    play = socket.assigns.play
    demo = demo(play, name)

    cond do
      demo == nil or done?(play, demo) or running?(play, demo) or demo in play.queue ->
        {:halt, socket}

      play.running ->
        {:halt, assign(socket, :play, %{play | queue: play.queue ++ [demo]})}

      true ->
        {:halt, assign(socket, :play, start(play, demo))}
    end
  end

  defp event("leave_demo", %{"demo" => name}, socket) do
    play = socket.assigns.play
    demo = demo(play, name)
    play = %{play | queue: List.delete(play.queue, demo)}
    play = if demo && running?(play, demo), do: play |> finish(demo) |> next(), else: play
    {:halt, assign(socket, :play, play)}
  end

  defp event("replay_demo", %{"demo" => name}, socket) do
    play = socket.assigns.play

    case demo(play, name) do
      nil ->
        {:halt, socket}

      demo ->
        play = if play.running, do: finish(play, elem(play.running, 0)), else: play
        play = %{play | queue: List.delete(play.queue, demo)}
        {:halt, assign(socket, :play, start(play, demo))}
    end
  end

  defp event(_event, _params, socket), do: {:cont, socket}

  defp info({:demo_step, ref}, %{assigns: %{play: %{running: {demo, ref}} = play}} = socket) do
    play = put_in(play.steps[demo], play.steps[demo] + 1)

    play =
      if done?(play, demo) do
        next(%{play | running: nil})
      else
        tick(play, demo, ref)
        play
      end

    {:halt, assign(socket, :play, play)}
  end

  defp info({:demo_step, _older}, socket), do: {:halt, socket}
  defp info(_message, socket), do: {:cont, socket}

  defp start(play, demo) do
    ref = make_ref()
    tick(play, demo, ref)
    put_in(%{play | running: {demo, ref}}.steps[demo], 0)
  end

  defp finish(play, demo),
    do: put_in(%{play | running: nil}.steps[demo], elem(play.demos[demo], 0))

  defp next(%{running: nil, queue: [demo | rest]} = play), do: start(%{play | queue: rest}, demo)
  defp next(play), do: play

  defp tick(play, demo, ref),
    do: Process.send_after(self(), {:demo_step, ref}, elem(play.demos[demo], 1))

  defp running?(%{running: {demo, _ref}}, demo), do: true
  defp running?(_play, _demo), do: false

  defp demo(play, name), do: Enum.find(Map.keys(play.demos), &(to_string(&1) == name))
end
