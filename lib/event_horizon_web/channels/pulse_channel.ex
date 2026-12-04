defmodule EventHorizonWeb.PulseChannel do
  @moduledoc """
  Tracks a visitor as online, or as reading a post, and delivers
  `EventHorizon.Pulse` updates.

  Updates arrive through Phoenix's fastlane: the broadcast is encoded once
  and written straight to the socket, so this process stays hibernated.
  """

  use Phoenix.Channel

  alias EventHorizon.Presence
  alias EventHorizon.Pulse
  alias EventHorizon.PubSubContract
  alias EhaPubsubMessages.Analytics.{BlogStatRequest, BlogVisit, SiteVisit}

  @impl true
  def join("pulse", _payload, socket) do
    send(self(), :track_visit)
    {:ok, Pulse.snapshot(), socket}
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
    if track_first?(Pulse.site_topic(), socket.assigns.client_ip) do
      publish(SiteVisit.new!(user_agent: socket.assigns.user_agent))
    end

    {:noreply, socket, :hibernate}
  end

  def handle_info({:track_reader, slug}, socket) do
    if track_first?(Pulse.blog_presence_topic(slug), socket.assigns.client_ip) do
      publish(BlogVisit.new!(slug: slug))
    else
      publish(BlogStatRequest.new!(slug: slug))
    end

    {:noreply, socket, :hibernate}
  end

  defp track_first?(topic, ip) do
    first? = Presence.get_by_key(topic, ip) == []

    {:ok, _ref} =
      Presence.track(self(), topic, ip, %{joined_at: System.system_time(:second), ip: ip})

    first?
  end

  defp publish(message), do: PubSubContract.publish!(EventHorizon.PubSub, message)
end
