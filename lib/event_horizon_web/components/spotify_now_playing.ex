defmodule EventHorizonWeb.Components.SpotifyNowPlaying do
  @moduledoc """
  Component for displaying Spotify now playing status.

  Renders both the idle and playing states; the `SiteStats` JS hook
  toggles them and fills the `data-np` fields as pulse updates arrive.
  """

  use Phoenix.Component

  attr :now_playing, :map, default: nil

  def spotify_now_playing(assigns) do
    ~H"""
    <a
      href={if @now_playing, do: @now_playing["url"], else: "#"}
      target={if @now_playing, do: "_blank", else: ""}
      rel="noopener noreferrer"
      data-np-link
      class="flex items-center gap-3 min-h-[75px] w-max bg-black/20 hover:bg-black/30 px-5 py-2.5 rounded-2xl transition-all duration-200 no-underline"
    >
      <.spotify_icon />
      <div class="text-sm">
        <div data-np-idle class={["text-gray-400", @now_playing && "hidden"]}>
          Nothing playing at the moment
        </div>
        <div data-np-playing class={[!@now_playing && "hidden"]}>
          <div class="text-xs text-gray-400">Currently playing</div>
          <div class="text-white font-medium" data-np="name">{field(@now_playing, "name")}</div>
          <div class="text-xs text-gray-300" data-np="artists">
            {field(@now_playing, "artists")}
          </div>
          <div class="text-xs text-gray-400" data-np="album_name">
            {field(@now_playing, "album_name")}
          </div>
        </div>
      </div>
    </a>
    """
  end

  defp field(nil, _key), do: nil
  defp field(now_playing, key), do: now_playing[key]

  defp spotify_icon(assigns) do
    ~H"""
    <svg viewBox="0 0 2931 2931" class="w-9 h-9 flex-shrink-0">
      <path
        fill="#2ebd59"
        d="M1465.5 0C656.1 0 0 656.1 0 1465.5S656.1 2931 1465.5 2931 2931 2274.9 2931 1465.5C2931 656.2 2274.9.1 1465.5 0zm672.1 2113.6c-26.3 43.2-82.6 56.7-125.6 30.4-344.1-210.3-777.3-257.8-1287.4-141.3-49.2 11.3-98.2-19.5-109.4-68.7-11.3-49.2 19.4-98.2 68.7-109.4C1242.1 1697.1 1721 1752 2107.3 1988c43 26.5 56.7 82.6 30.3 125.6zm179.3-398.9c-33.1 53.8-103.5 70.6-157.2 37.6-393.8-242.1-994.4-312.2-1460.3-170.8-60.4 18.3-124.2-15.8-142.6-76.1-18.2-60.4 15.9-124.1 76.2-142.5 532.2-161.5 1193.9-83.3 1646.2 194.7 53.8 33.1 70.8 103.4 37.7 157.1zm15.4-415.6c-472.4-280.5-1251.6-306.3-1702.6-169.5-72.4 22-149-18.9-170.9-91.3-21.9-72.4 18.9-149 91.4-171 517.7-157.1 1378.2-126.8 1922 196 65.1 38.7 86.5 122.8 47.9 187.8-38.5 65.2-122.8 86.7-187.8 48z"
      />
    </svg>
    """
  end
end
