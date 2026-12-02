defmodule TymeslotWeb.Registration.SignupComponent do
  @moduledoc "New hosts join through the same bredKey flow as returning hosts."
  defdelegate auth_signup(assigns), to: TymeslotWeb.Session.LoginComponent, as: :auth_login
end
