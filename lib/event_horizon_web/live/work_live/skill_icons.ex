defmodule EventHorizonWeb.WorkLive.SkillIcons do
  use Phoenix.Component
  use EventHorizonWeb, :verified_routes

  attr :icon, :string, required: true

  def skill_icon(assigns) do
    ~H"""
    <svg viewBox="0 0 128 128" aria-hidden="true">
      <use href={~p"/images/skills.svg" <> "##{@icon}"} />
    </svg>
    """
  end
end
