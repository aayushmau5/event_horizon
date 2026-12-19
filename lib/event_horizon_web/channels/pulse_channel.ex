defmodule EventHorizonWeb.PulseChannel do
  @moduledoc """
  Tracks a visitor as online, or as reading a post, and delivers
  `EventHorizon.Pulse` updates.

  Updates arrive through Phoenix's fastlane: the broadcast is encoded once
  and written straight to the socket, so this process stays hibernated.
  """

  use Phoenix.Channel

  alias EventHorizon.ChatAmbient
  alias EventHorizon.Presence
  alias EventHorizon.Pulse
  alias EventHorizon.PubSubContract
  alias EventHorizon.RateLimiter
  alias EhaPubsubMessages.Analytics.{BlogStatRequest, BlogVisit, SiteVisit}

  @visit_window :timer.minutes(30)

  @impl true
  def join("pulse", _payload, socket) do
    send(self(), :track_visit)
    {:ok, Map.put(Pulse.snapshot(), :days, Pulse.history()), socket}
  end

  def join("pulse:blog:" <> slug, _payload, socket) do
    if EventHorizon.Blog.get_blog(slug) do
      send(self(), {:track_reader, slug})
      {:ok, Pulse.blog_live(slug), socket}
    else
      {:error, %{reason: "not_found"}}
    end
  end

  @impl true
  def handle_info(:track_visit, socket) do
    ip = socket.assigns.client_ip

    if track_first?(Pulse.site_topic(), ip) and counted?(:site_visit, ip) do
      publish(SiteVisit.new!(user_agent: socket.assigns.user_agent))
    end

    {:noreply, socket, :hibernate}
  end

  def handle_info({:track_reader, slug}, socket) do
    ip = socket.assigns.client_ip

    cond do
      track_first?(Pulse.blog_presence_topic(slug), ip) and counted?({:blog_visit, slug}, ip) ->
        publish(BlogVisit.new!(slug: slug))
        ChatAmbient.reading(slug)

      not Pulse.blog_cached?(slug) ->
        publish(BlogStatRequest.new!(slug: slug))

      true ->
        :ok
    end

    {:noreply, socket, :hibernate}
  end

  defp track_first?(topic, ip) do
    first? = Presence.get_by_key(topic, ip) == []

    {:ok, _ref} =
      Presence.track(self(), topic, ip, %{joined_at: System.system_time(:second), ip: ip})

    first?
  end

  defp counted?(bucket, ip), do: RateLimiter.hit(bucket, ip, 1, @visit_window) == :ok

  defp publish(message), do: PubSubContract.publish!(EventHorizon.PubSub, message)
end
