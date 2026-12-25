defmodule SutrauiDemoWeb.Components.AvatarLive do
  use SutrauiDemoWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Avatar")}
  end

  def render(assigns) do
    ~H"""
    <Layouts.docs flash={@flash} current_path="/docs/components/avatar">
      <.docs_header
        title="Avatar"
        description="An image element with a fallback for representing the user."
      />

      <.component_demo
        title="Default"
        code={~s|<.avatar src="https://github.com/shadcn.png" alt="User" />|}
      >
        <.avatar src="https://github.com/shadcn.png" alt="User" />
      </.component_demo>

      <.section_heading id="with-initials">With Initials Fallback</.section_heading>
      <.prose>
        Use the
        <.inline_code>initials</.inline_code>
        prop to display fallback text when no image is provided or if the image fails to load.
      </.prose>

      <.component_demo title="Initials" code={initials_code()}>
        <div class="flex items-center gap-4">
          <.avatar initials="JD" />
          <.avatar initials="AB" />
          <.avatar initials="ZK" />
        </div>
      </.component_demo>

      <.section_heading id="sizes">Sizes</.section_heading>
      <.prose>
        Use the
        <.inline_code>size</.inline_code>
        prop to change the avatar size.
      </.prose>

      <.component_demo title="Sizes" code={sizes_code()}>
        <div class="flex items-end gap-4">
          <div class="text-center space-y-2">
            <.avatar src="https://github.com/shadcn.png" alt="User" size="sm" />
            <span class="block text-xs" style="color: var(--fg-muted);">sm</span>
          </div>
          <div class="text-center space-y-2">
            <.avatar src="https://github.com/shadcn.png" alt="User" size="md" />
            <span class="block text-xs" style="color: var(--fg-muted);">md</span>
          </div>
          <div class="text-center space-y-2">
            <.avatar src="https://github.com/shadcn.png" alt="User" size="lg" />
            <span class="block text-xs" style="color: var(--fg-muted);">lg</span>
          </div>
          <div class="text-center space-y-2">
            <.avatar src="https://github.com/shadcn.png" alt="User" size="xl" />
            <span class="block text-xs" style="color: var(--fg-muted);">xl</span>
          </div>
        </div>
      </.component_demo>

      <.section_heading id="shapes">Shapes</.section_heading>
      <.prose>
        Use the
        <.inline_code>shape</.inline_code>
        prop to switch between circle and square avatars.
      </.prose>

      <.component_demo title="Shapes" code={shapes_code()}>
        <div class="flex items-center gap-4">
          <div class="text-center space-y-2">
            <.avatar src="https://github.com/shadcn.png" alt="User" shape="circle" />
            <span class="block text-xs" style="color: var(--fg-muted);">circle</span>
          </div>
          <div class="text-center space-y-2">
            <.avatar src="https://github.com/shadcn.png" alt="User" shape="square" />
            <span class="block text-xs" style="color: var(--fg-muted);">square</span>
          </div>
        </div>
      </.component_demo>

      <.section_heading id="fallback-icon">Custom Fallback Icon</.section_heading>
      <.prose>
        Use the
        <.inline_code>:fallback</.inline_code>
        slot for custom fallback content like icons.
      </.prose>

      <.component_demo title="Custom Fallback" code={fallback_code()}>
        <div class="flex items-center gap-4">
          <.avatar>
            <:fallback>
              <.icon name="lucide-user" class="size-5" />
            </:fallback>
          </.avatar>
          <.avatar>
            <:fallback>
              <.icon name="lucide-users" class="size-5" />
            </:fallback>
          </.avatar>
        </div>
      </.component_demo>

      <.section_heading id="avatar-group">Avatar Group</.section_heading>
      <.prose>
        <.inline_code>.avatar_group</.inline_code>
        stacks people and counts the rest. Its accessible name lists everyone.
      </.prose>

      <.component_demo title="Avatar Group" code={group_code()}>
        <.avatar_group id="demo-avatar-group" label="Reviewers" people={people()} max={3} size="md" />
      </.component_demo>

      <.section_heading id="with-status">Status</.section_heading>
      <.prose>
        <.inline_code>status</.inline_code>
        adds a dot and a word for screen readers. Your app supplies it, for example from Phoenix
        Presence.
      </.prose>

      <.component_demo title="Status" code={status_code()}>
        <div class="flex items-center gap-6">
          <.avatar initials="AR" status="online" />
          <.avatar initials="BI" status="away" />
          <.avatar initials="CD" status="offline" />
        </div>
      </.component_demo>
    </Layouts.docs>
    """
  end

  defp initials_code do
    """
    <.avatar initials="JD" />
    <.avatar initials="AB" />
    <.avatar initials="ZK" />\
    """
  end

  defp sizes_code do
    """
    <.avatar src="/avatar.png" size="sm" />
    <.avatar src="/avatar.png" size="md" />
    <.avatar src="/avatar.png" size="lg" />
    <.avatar src="/avatar.png" size="xl" />\
    """
  end

  defp shapes_code do
    """
    <.avatar src="/avatar.png" shape="circle" />
    <.avatar src="/avatar.png" shape="square" />\
    """
  end

  defp fallback_code do
    """
    <.avatar>
      <:fallback>
        <.icon name="lucide-user" class="size-5" />
      </:fallback>
    </.avatar>\
    """
  end

  defp people do
    [
      %{name: "Asha Rao", status: "online"},
      %{name: "Ben Ito", status: "away"},
      %{name: "Carla Diaz"},
      %{name: "Deniz Kaya"},
      %{name: "Efe Obi"}
    ]
  end

  defp group_code do
    """
    <.avatar_group id="reviewers" label="Reviewers" people={@reviewers} max={3} />

    # each person: %{name: "Asha Rao", src: "/asha.jpg", status: "online"}\
    """
  end

  defp status_code do
    """
    <.avatar initials="AR" status="online" />
    <.avatar initials="BI" status="away" />
    <.avatar initials="CD" status="offline" />\
    """
  end
end
