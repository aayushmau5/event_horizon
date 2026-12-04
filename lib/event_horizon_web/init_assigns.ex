defmodule EventHorizonWeb.InitAssigns do
  import Phoenix.{Component, LiveView}

  @overlays ~w(chat jukebox)

  def on_mount(:default, _params, _session, socket) do
    socket =
      socket
      |> attach_current_path_hook()
      |> attach_overlay_hook()
      |> attach_gc_hook()
      |> assign(:page_title, "Aayush Sahu - Developer & Explorer")
      |> assign(:overlays, enabled_overlays(socket))

    {:cont, socket}
  end

  def attach_current_path_hook(socket) do
    attach_hook(socket, :attach_path_hook, :handle_params, fn
      _params, url, socket ->
        url = URI.parse(url)

        socket =
          socket
          |> assign(:current_path, url.path)

        {:cont, socket}
    end)
  end

  defp attach_overlay_hook(socket) do
    attach_hook(socket, :overlay_hook, :handle_event, fn
      "enable_overlay", %{"name" => name}, socket when name in @overlays ->
        {:halt, update(socket, :overlays, &Enum.uniq([name | &1]))}

      _event, _params, socket ->
        {:cont, socket}
    end)
  end

  defp attach_gc_hook(socket) do
    if connected?(socket) do
      Process.flag(:fullsweep_after, 0)
      send(self(), :gc_after_mount)

      attach_hook(socket, :gc_hook, :handle_info, fn
        :gc_after_mount, socket ->
          :erlang.garbage_collect()
          send(socket.transport_pid, :garbage_collect)
          {:halt, socket}

        _msg, socket ->
          {:cont, socket}
      end)
    else
      socket
    end
  end

  defp enabled_overlays(socket) do
    case connected?(socket) && get_connect_params(socket) do
      %{"overlays" => overlays} when is_list(overlays) ->
        Enum.filter(@overlays, &(&1 in overlays))

      _ ->
        []
    end
  end
end
