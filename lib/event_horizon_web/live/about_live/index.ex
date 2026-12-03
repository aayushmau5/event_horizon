defmodule EventHorizonWeb.AboutLive.Index do
  use EventHorizonWeb, :live_view

  @megu_stamps [
    %{
      id: 0,
      src: "/images/megu.jpeg"
    },
    %{
      id: 1,
      src: "/images/cat.jpg"
    },
    %{
      id: 2,
      src: "/images/megu-space.webp"
    },
    %{
      id: 3,
      src: "/images/megu-banana.webp"
    }
  ]

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(page_title: "About | Aayush Sahu")
     |> stream(:megu_stamps, Enum.map(@megu_stamps, &digest_src(&1, socket)))}
  end

  defp digest_src(stamp, socket) do
    %{stamp | src: static_path(socket, stamp.src)}
  end
end
