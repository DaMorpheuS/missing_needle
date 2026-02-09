defmodule MissingNeedleWeb.Router do
  use MissingNeedleWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {MissingNeedleWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug MissingNeedleWeb.UserAuth, :fetch_current_user
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  pipeline :require_authenticated_user do
    plug MissingNeedleWeb.UserAuth, :require_authenticated_user
  end

  pipeline :redirect_if_user_is_authenticated do
    plug MissingNeedleWeb.UserAuth, :redirect_if_user_is_authenticated
  end

  scope "/", MissingNeedleWeb do
    pipe_through [:browser, :require_authenticated_user]

    live "/", PageLive, :index
    live "/locations", LocationLive.Index, :index
    live "/items", ItemLive.Index, :index
    live "/profile", UserLive.Profile, :edit
    live "/admin/users", AdminLive.Users, :index
  end

  scope "/", MissingNeedleWeb do
    pipe_through [:browser, :redirect_if_user_is_authenticated]

    live "/login", UserLoginLive, :new
  end

  scope "/", MissingNeedleWeb do
    pipe_through [:browser]

    post "/login", UserSessionController, :create
    delete "/logout", UserSessionController, :delete
  end

  # Other scopes may use custom stacks.
  # scope "/api", MissingNeedleWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:missing_needle, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: MissingNeedleWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
