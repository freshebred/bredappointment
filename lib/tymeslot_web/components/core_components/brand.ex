defmodule TymeslotWeb.Components.CoreComponents.Brand do
  @moduledoc "Brand-related components (logos, marks) extracted from CoreComponents."
  use Phoenix.Component

  @doc """
  Renders the bredAppointment logo.

  ## Attributes
    * `mode` - Either :full (logo + text) or :icon (logo only). Defaults to :full.
    * `class` - Additional CSS classes for the container.
    * `img_class` - Additional CSS classes for the image element.
  """
  attr :mode, :atom, default: :full, values: [:full, :icon]
  attr :class, :string, default: nil
  attr :img_class, :string, default: "h-10"

  @spec logo(map()) :: Phoenix.LiveView.Rendered.t()
  def logo(assigns) do
    ~H"""
    <div class={["flex items-center", @class]}>
      <%= if @mode == :full do %>
        <img
          src="/images/brand/logo-with-text.png"
          alt="bredAppointment"
          width="3600"
          height="1125"
          class={[@img_class, "w-auto rounded-token-lg bg-tymeslot-900"]}
        />
      <% else %>
        <img
          src="/images/brand/icon.png"
          alt="bredAppointment"
          width="3000"
          height="3000"
          class={[@img_class, "w-auto"]}
        />
      <% end %>
    </div>
    """
  end
end
