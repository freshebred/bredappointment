defmodule TymeslotWeb.Session.LoginComponent do
  @moduledoc "The bredKey sign-in screen shared by new and returning hosts."
  use TymeslotWeb, :html

  @spec auth_login(map()) :: Phoenix.LiveView.Rendered.t()
  def auth_login(assigns) do
    ~H"""
    <div class="bread-page bread-auth">
      <header class="bread-nav">
        <div class="bread-wrap">
          <a href="/" class="bread-brand" aria-label="bredAppointment home">
            <img src="/images/brand/logo.svg" width="36" height="36" alt="" />
            <span>bredAppointment</span>
          </a>
        </div>
      </header>
      <main class="bread-auth-main">
        <section class="bread-auth-card">
          <img src="/images/brand/logo.svg" width="52" height="52" alt="" />
          <h1>Your booking page</h1>
          <p>Use your bredKey account to create a page or manage your bookings.</p>
          <a href="/auth/bredkey" class="bread-provider" data-bredkey-login aria-label="Sign in with Bredkey">
            Sign in with <img src="/images/brand/bredkey-wordmark.png" alt="bredKey" />
          </a>
        </section>
      </main>
      <footer class="bread-footer"><div class="bread-wrap">
        <a href="/">bredAppointment</a>
        <a href="https://github.com/freshebred/bredappointment">Source code</a>
      </div></footer>
    </div>
    """
  end
end
