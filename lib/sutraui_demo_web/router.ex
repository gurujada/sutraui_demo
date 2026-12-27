defmodule SutrauiDemoWeb.Router do
  use SutrauiDemoWeb, :router

  pipeline :browser do
    plug(:accepts, ["html"])
    plug(:fetch_session)
    plug(:fetch_live_flash)
    plug(:put_root_layout, html: {SutrauiDemoWeb.Layouts, :root})
    plug(:protect_from_forgery)
    plug(:put_secure_browser_headers)
  end

  # Not for the tools in /dev, which have inline styles
  pipeline :strict_csp do
    plug(SutrauiDemoWeb.CSP)
  end

  pipeline :api do
    plug(:accepts, ["json"])
  end

  scope "/", SutrauiDemoWeb do
    pipe_through([:browser, :strict_csp])

    live_session :default,
      session: {SutrauiDemoWeb.CSP, :session, []},
      on_mount: {SutrauiDemoWeb.CSP, :default} do
      live("/", LandingLive, :index)

      # Documentation pages
      live("/docs", Docs.IntroductionLive, :index)
      live("/docs/installation", Docs.InstallationLive, :index)
      live("/docs/theming", Docs.ThemingLive, :index)

      # Component pages
      live("/docs/components", Components.IndexLive, :index)
      live("/docs/components/button", Components.ButtonLive, :index)
      live("/docs/components/badge", Components.BadgeLive, :index)
      live("/docs/components/card", Components.CardLive, :index)
      live("/docs/components/input", Components.InputLive, :index)
      live("/docs/components/select", Components.SelectLive, :index)
      live("/docs/components/dialog", Components.DialogLive, :index)
      live("/docs/components/toast", Components.ToastLive, :index)
      live("/docs/components/tabs", Components.TabsLive, :index)
      live("/docs/components/table", Components.TableLive, :index)
      live("/docs/components/dropdown-menu", Components.DropdownMenuLive, :index)
      live("/docs/components/textarea", Components.TextareaLive, :index)
      live("/docs/components/checkbox", Components.CheckboxLive, :index)
      live("/docs/components/switch", Components.SwitchLive, :index)
      live("/docs/components/radio-group", Components.RadioGroupLive, :index)
      live("/docs/components/slider", Components.SliderLive, :index)
      live("/docs/components/range-slider", Components.RangeSliderLive, :index)
      live("/docs/components/live-select", Components.LiveSelectLive, :index)
      live("/docs/components/alert", Components.AlertLive, :index)
      live("/docs/components/progress", Components.ProgressLive, :index)
      live("/docs/components/spinner", Components.SpinnerLive, :index)
      live("/docs/components/skeleton", Components.SkeletonLive, :index)
      live("/docs/components/empty", Components.EmptyLive, :index)
      live("/docs/components/avatar", Components.AvatarLive, :index)
      live("/docs/components/kbd", Components.KbdLive, :index)
      live("/docs/components/label", Components.LabelLive, :index)
      live("/docs/components/tooltip", Components.TooltipLive, :index)
      live("/docs/components/popover", Components.PopoverLive, :index)
      live("/docs/components/breadcrumb", Components.BreadcrumbLive, :index)
      live("/docs/components/pagination", Components.PaginationLive, :index)
      live("/docs/components/tab-nav", Components.TabNavLive, :index)
      live("/docs/components/drawer", Components.DrawerLive, :index)
      live("/docs/components/accordion", Components.AccordionLive, :index)
      live("/docs/components/carousel", Components.CarouselLive, :index)
      live("/docs/components/command", Components.CommandLive, :index)
      live("/docs/components/flash", Components.FlashLive, :index)
      live("/docs/components/header", Components.HeaderLive, :index)
      live("/docs/components/input-group", Components.InputGroupLive, :index)
      live("/docs/components/item", Components.ItemLive, :index)
      live("/docs/components/loading-state", Components.LoadingStateLive, :index)
      live("/docs/components/theme-switcher", Components.ThemeSwitcherLive, :index)
      live("/docs/components/separator", Components.SeparatorLive, :index)
      live("/docs/components/marquee", Components.MarqueeLive, :index)
      live("/docs/components/stepper", Components.StepperLive, :index)
      live("/docs/components/hover-card", Components.HoverCardLive, :index)
      live("/docs/components/calendar", Components.CalendarLive, :index)
      live("/docs/components/command-palette", Components.CommandPaletteLive, :index)
      live("/docs/components/confirm", Components.ConfirmLive, :index)
      live("/docs/components/time", Components.TimeLive, :index)
      live("/docs/components/date-picker", Components.DatePickerLive, :index)
      live("/docs/components/input-otp", Components.InputOTPLive, :index)
      live("/docs/components/timeline", Components.TimelineLive, :index)
      live("/docs/components/file-upload", Components.FileUploadLive, :index)
      live("/docs/components/context-menu", Components.ContextMenuLive, :index)
      live("/docs/components/tree-view", Components.TreeViewLive, :index)
      live("/docs/components/response", Components.ResponseLive, :index)
      live("/docs/components/activity", Components.ActivityLive, :index)
      live("/docs/components/chat", Components.ChatLive, :index)
      live("/docs/components/async", Components.AsyncLive, :index)
      live("/docs/components/rows-for", Components.RowsForLive, :index)
      live("/docs/components/sortable", Components.SortableLive, :index)
      live("/docs/components/form-guard", Components.FormGuardLive, :index)
      live("/docs/components/url-tabs", Components.UrlTabsLive, :overview)
      live("/docs/components/url-tabs/members", Components.UrlTabsLive, :members)
      live("/docs/components/url-tabs/notes", Components.UrlTabsLive, :notes)
      live("/docs/components/url-tabs/pages/overview", Components.NavTabs.OverviewLive, :index)
      live("/docs/components/url-tabs/pages/people", Components.NavTabs.PeopleLive, :index)
      live("/docs/components/url-tabs/pages/billing", Components.NavTabs.BillingLive, :index)
    end
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:sutraui_demo, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through(:browser)

      live_dashboard("/dashboard", metrics: SutrauiDemoWeb.Telemetry)
      forward("/mailbox", Plug.Swoosh.MailboxPreview)
    end
  end

  # Last, so that it does not hide /dev
  scope "/", SutrauiDemoWeb do
    pipe_through([:browser, :strict_csp])

    get("/*path", NotFoundController, :not_found)
  end
end
