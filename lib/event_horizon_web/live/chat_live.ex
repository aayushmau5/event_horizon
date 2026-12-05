defmodule EventHorizonWeb.ChatLive do
  @moduledoc """
  Embedded LiveView that renders a floating chat overlay.
  Uses PubSub for real-time messaging between site visitors.
  """

  use EventHorizonWeb, :live_view

  alias EventHorizon.Chat
  alias EventHorizon.ChatBuffer
  alias EventHorizon.ChatCommands
  alias EventHorizon.ChatNotifier
  alias EventHorizon.ClientIP
  alias EventHorizon.Presence
  alias EventHorizon.RateLimiter

  @pubsub EventHorizon.PubSub
  @admin_key "aayush"
  @max_message_length 280
  @message_limit 5
  @message_window :timer.seconds(5)
  @login_limit 5
  @login_window :timer.minutes(15)
  @user_id_pattern ~r/\A[A-Za-z0-9_-]{8}\z/

  @impl true
  def mount(_params, session, socket) do
    user_id = generate_user_id()
    username = "anon-" <> String.slice(user_id, 0, 4)

    history =
      if connected?(socket) do
        try do
          ChatBuffer.recent()
        catch
          :exit, _ -> []
        end
      else
        []
      end

    grouped_history = mark_continuations(history)

    socket =
      socket
      |> assign(
        open: false,
        username: username,
        nick: nil,
        user_id: user_id,
        message: "",
        unread_count: 0,
        admin: false,
        show_login: false,
        login_error: nil,
        command_error: nil,
        notify_enabled: ChatNotifier.enabled?(),
        actions: ChatCommands.actions(),
        client_ip: ClientIP.from_session(session),
        last_group_key: last_group_key(history)
      )
      |> stream(:messages, grouped_history)

    socket =
      if connected?(socket) do
        Phoenix.PubSub.subscribe(@pubsub, Chat.topic())
        push_event(socket, "store_identity", %{user_id: user_id})
      else
        socket
      end

    {:ok, socket, layout: false}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div
      id="chat-overlay-inner"
      class="chat-overlay"
      phx-hook=".ChatClickOutside"
      data-close={close_chat()}
    >
      <%!-- Chat toggle --%>
      <button
        id="chat-bubble-btn"
        class="chat-bubble-btn"
        phx-click={open_chat()}
        aria-label="Open chat"
      >
        <span class="chat-bubble-text">~/chat</span>
        <span :if={@unread_count > 0} class="chat-unread-badge">
          {min(@unread_count, 99)}
        </span>
      </button>

      <%!-- Chat panel --%>
      <div
        id="chat-panel"
        class="chat-panel"
        style="display:none"
        phx-hook=".ChatPanel"
      >
        <div class="chat-panel-header">
          <div class="chat-panel-title">
            <span class="chat-panel-prompt">$</span>
            <span>chat</span>
            <span class="chat-panel-dot" aria-hidden="true">&middot;</span>
            <span class="chat-panel-brief">talk with whoever's here</span>
          </div>
          <div class="chat-header-actions">
            <div class="chat-menu-wrapper">
              <button
                id="chat-menu-btn"
                class="chat-close-btn"
                phx-click={JS.toggle(to: "#chat-menu-dropdown")}
                aria-label="Menu"
              >
                <.icon name="hero-ellipsis-vertical" class="w-4 h-4" />
              </button>
              <div
                id="chat-menu-dropdown"
                class="chat-menu-dropdown"
                style="display:none"
              >
                <%= if @admin do %>
                  <button
                    class="chat-menu-item"
                    phx-click={JS.hide(to: "#chat-menu-dropdown") |> JS.push("sign_out")}
                  >
                    Sign out
                  </button>
                <% else %>
                  <button
                    class="chat-menu-item"
                    phx-click={JS.hide(to: "#chat-menu-dropdown") |> JS.push("show_login")}
                  >
                    Sign in as Aayush
                  </button>
                <% end %>
              </div>
            </div>
            <button
              id="chat-close-btn"
              class="chat-close-btn"
              phx-click={close_chat()}
              aria-label="Close chat"
            >
              <.icon name="hero-x-mark" class="w-4 h-4" />
            </button>
          </div>
        </div>

        <p :if={@notify_enabled} id="chat-notice" class="chat-notice">
          Aayush gets a phone notification for messages here. Don't misuse it.
        </p>

        <%!-- Login form --%>
        <div
          id="chat-login"
          class="chat-login-form"
          style={if(!@show_login, do: "display:none")}
        >
          <.form for={%{}} id="chat-login-form" phx-submit="authenticate" class="chat-login-inner">
            <input
              type="password"
              name="password"
              placeholder="Password"
              class="chat-input"
              id="chat-password-field"
              autocomplete="off"
            />
            <button type="submit" class="chat-send-btn" aria-label="Sign in">
              <.icon name="hero-arrow-right" class="w-4 h-4" />
            </button>
          </.form>
          <p :if={@login_error} class="chat-login-error">{@login_error}</p>
        </div>

        <div id="chat-messages" class="chat-messages" phx-update="stream">
          <div id="chat-empty" class="hidden only:flex chat-empty-state">
            <p>No messages yet. Say hi! 👋</p>
          </div>
          <div
            :for={{id, msg} <- @streams.messages}
            id={id}
            class={entry_class(msg, @user_id)}
          >
            <.chat_entry msg={msg} />
          </div>
        </div>

        <div id="chat-composer" class="chat-composer">
          <p :if={@command_error} id="chat-command-error" class="chat-command-error">
            {@command_error}
          </p>

          <div
            id="chat-me-actions"
            class="chat-chip-row"
            style="display:none"
            data-show={JS.show(to: "#chat-me-actions", display: "flex")}
            data-hide={JS.hide(to: "#chat-me-actions")}
          >
            <button
              :for={action <- @actions}
              type="button"
              class="chat-chip chat-chip-action"
              phx-click={
                JS.dispatch("chat:prefill", to: "#chat-input-field", detail: %{text: ""})
                |> JS.push("command", value: %{text: "/me " <> action})
              }
            >
              {action}
            </button>
          </div>

          <div id="chat-commands" class="chat-chip-row">
            <button
              id="chat-cmd-nick"
              type="button"
              class="chat-chip"
              title="Change your name"
              phx-click={
                JS.hide(to: "#chat-me-actions")
                |> JS.dispatch("chat:prefill", to: "#chat-input-field", detail: %{text: "/nick "})
              }
            >
              {"/nick <name>"}
            </button>
            <button
              id="chat-cmd-me"
              type="button"
              class="chat-chip"
              title="Do an action"
              phx-click={JS.toggle(to: "#chat-me-actions", display: "flex")}
            >
              /me
            </button>
            <button
              id="chat-cmd-shrug"
              type="button"
              class="chat-chip"
              phx-click={JS.push("command", value: %{text: "/shrug"})}
            >
              /shrug
            </button>
          </div>
        </div>

        <.form
          for={%{}}
          id="chat-form"
          phx-submit="send_message"
          phx-hook="ResetForm"
          class="chat-input-form"
          autocomplete="off"
        >
          <input
            type="text"
            name="message"
            value={@message}
            placeholder="Type a message..."
            class="chat-input"
            maxlength="280"
            id="chat-input-field"
          />
          <button type="submit" class="chat-send-btn" aria-label="Send message">
            <svg
              xmlns="http://www.w3.org/2000/svg"
              viewBox="0 0 20 20"
              fill="currentColor"
              class="w-4 h-4"
            >
              <path d="M3.105 2.288a.75.75 0 0 0-.826.95l1.414 4.926A1.5 1.5 0 0 0 5.135 9.25h6.115a.75.75 0 0 1 0 1.5H5.135a1.5 1.5 0 0 0-1.442 1.086l-1.414 4.926a.75.75 0 0 0 .826.95 28.897 28.897 0 0 0 15.293-7.155.75.75 0 0 0 0-1.114A28.897 28.897 0 0 0 3.105 2.288Z" />
            </svg>
          </button>
        </.form>
      </div>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".ChatPanel">
      export default {
        mounted() {
          this.el.addEventListener("chat:opened", () => {
            this.scrollToBottom();
            const input = this.el.querySelector('#chat-input-field');
            if (input) requestAnimationFrame(() => input.focus());
          });

          this.el.addEventListener("chat:prefill", (e) => {
            const input = e.target;
            input.value = e.detail.text;
            input.focus();
            input.setSelectionRange(input.value.length, input.value.length);
            this.toggleActions(input.value);
          });

          this.el.addEventListener("input", (e) => {
            if (e.target.id === "chat-input-field") this.toggleActions(e.target.value);
          });

          this.handleEvent("reset-form", () => this.toggleActions(""));
        },
        toggleActions(value) {
          const row = this.el.querySelector('#chat-me-actions');
          if (!row) return;
          const command = value.toLowerCase().startsWith("/me") ? row.dataset.show : row.dataset.hide;
          this.liveSocket.execJS(row, command);
        },
        updated() {
          if (this.el.style.display !== 'none') this.scrollToBottom();
        },
        scrollToBottom() {
          const messages = this.el.querySelector('#chat-messages');
          if (messages) {
            requestAnimationFrame(() => {
              messages.scrollTop = messages.scrollHeight;
            });
          }
        }
      }
    </script>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".ChatClickOutside">
      export default {
        mounted() {
          if (sessionStorage.getItem("overlay_autoopen") === "chat") {
            sessionStorage.removeItem("overlay_autoopen");
            this.el.querySelector("#chat-bubble-btn")?.click();
          }
          const stored = localStorage.getItem("chat_user_id");
          if (stored) {
            this.pushEvent("restore_identity", {
              user_id: stored,
              nick: localStorage.getItem("chat_nick")
            });
          }
          this.handleEvent("store_identity", ({user_id}) => {
            if (!localStorage.getItem("chat_user_id")) {
              localStorage.setItem("chat_user_id", user_id);
            }
          });
          this.handleEvent("store_nick", ({nick}) => {
            localStorage.setItem("chat_nick", nick);
          });

          this._onClickOutside = (e) => {
            const panel = this.el.querySelector('#chat-panel');
            if (panel && panel.style.display !== 'none' && !this.el.contains(e.target)) {
              this.liveSocket.execJS(this.el, this.el.dataset.close);
            }
          };
          document.addEventListener("mousedown", this._onClickOutside);
        },
        destroyed() {
          document.removeEventListener("mousedown", this._onClickOutside);
        }
      }
    </script>
    """
  end

  @impl true
  def handle_event("open_chat", _params, socket) do
    {:noreply, assign(socket, open: true, unread_count: 0)}
  end

  def handle_event("close_chat", _params, socket) do
    {:noreply, assign(socket, open: false, show_login: false)}
  end

  def handle_event("show_login", _params, socket) do
    {:noreply, assign(socket, show_login: true, login_error: nil)}
  end

  def handle_event("authenticate", %{"password" => password}, socket) when is_binary(password) do
    case RateLimiter.hit(:chat_login, socket.assigns.client_ip, @login_limit, @login_window) do
      :ok ->
        {:noreply, check_password(socket, password)}

      {:error, :rate_limited} ->
        {:noreply, assign(socket, login_error: "Too many attempts. Try again later.")}
    end
  end

  def handle_event("restore_identity", %{"user_id" => user_id} = params, socket)
      when is_binary(user_id) do
    if Regex.match?(@user_id_pattern, user_id) do
      nick = if ChatCommands.valid_nick?(params["nick"]), do: params["nick"]
      {:noreply, restore_identity(socket, user_id, nick)}
    else
      {:noreply, socket}
    end
  end

  def handle_event("sign_out", _params, socket) do
    Presence.untrack(self(), Chat.admin_topic(), @admin_key)
    socket = assign(socket, admin: false)

    {:noreply, assign(socket, username: display_name(socket.assigns))}
  end

  def handle_event("send_message", %{"message" => text}, socket) when is_binary(text) do
    {:noreply,
     socket
     |> submit(String.trim(text))
     |> push_event("reset-form", %{id: "chat-form"})}
  end

  def handle_event("command", %{"text" => text}, socket) when is_binary(text) do
    {:noreply, submit(socket, text)}
  end

  @impl true
  def handle_info({:chat_message, msg}, socket) do
    key = group_key(msg)
    continuation = key != nil and key == socket.assigns.last_group_key
    msg = Map.put(msg, :continuation, continuation)

    socket =
      socket
      |> assign(last_group_key: key)
      |> stream_insert(:messages, msg)

    socket =
      if !socket.assigns.open and Chat.kind(msg) != :ambient do
        assign(socket, unread_count: socket.assigns.unread_count + 1)
      else
        socket
      end

    {:noreply, socket}
  end

  def handle_info(_msg, socket), do: {:noreply, socket}

  defp open_chat do
    JS.hide(to: "#chat-bubble-btn")
    |> JS.show(to: "#chat-panel", display: "flex")
    |> JS.dispatch("chat:opened", to: "#chat-panel")
    |> JS.push("open_chat")
  end

  defp close_chat do
    JS.hide(to: "#chat-panel")
    |> JS.hide(to: "#chat-menu-dropdown")
    |> JS.show(to: "#chat-bubble-btn", display: "flex")
    |> JS.push("close_chat")
  end

  defp check_password(socket, password) do
    configured = Application.get_env(:event_horizon, :chat_admin_password)

    if configured && configured != "" && Plug.Crypto.secure_compare(password, configured) do
      Presence.track(self(), Chat.admin_topic(), @admin_key, %{})
      assign(socket, admin: true, username: "Aayush", show_login: false, login_error: nil)
    else
      assign(socket, login_error: "Wrong password")
    end
  end

  defp restore_identity(socket, user_id, nick) do
    socket = assign(socket, user_id: user_id, nick: nick)

    history =
      try do
        ChatBuffer.recent()
      catch
        :exit, _ -> []
      end

    socket
    |> assign(username: display_name(socket.assigns), last_group_key: last_group_key(history))
    |> stream(:messages, mark_continuations(history), reset: true)
  end

  defp display_name(%{admin: true}), do: "Aayush"
  defp display_name(%{nick: nick}) when is_binary(nick), do: nick
  defp display_name(%{user_id: user_id}), do: "anon-" <> String.slice(user_id, 0, 4)

  defp submit(socket, ""), do: socket

  defp submit(socket, text) do
    case ChatCommands.parse(text) do
      {:error, reason} -> assign(socket, command_error: reason)
      {:nick, name} -> change_nick(socket, name)
      {:message, text} -> post_message(socket, text)
      {:me, action} -> post(socket, build_message(socket, :action, %{text: action}))
    end
  end

  defp post_message(socket, text) do
    if valid_message?(text) do
      post(socket, build_message(socket, :message, %{text: text}))
    else
      assign(socket, command_error: "Messages are #{@max_message_length} characters max")
    end
  end

  defp change_nick(%{assigns: %{admin: true}} = socket, _name) do
    assign(socket, command_error: "You're signed in as Aayush")
  end

  defp change_nick(%{assigns: %{username: name}} = socket, name) do
    assign(socket, command_error: nil)
  end

  defp change_nick(socket, name) do
    if message_allowed?(socket) do
      old_name = socket.assigns.username
      Chat.publish(build_message(socket, :nick, %{text: "#{old_name} is now #{name}"}))

      socket
      |> assign(nick: name, username: name, command_error: nil)
      |> push_event("store_nick", %{nick: name})
    else
      socket
    end
  end

  defp post(socket, message) do
    if message_allowed?(socket), do: Chat.publish(message)
    assign(socket, command_error: nil)
  end

  defp build_message(socket, kind, fields) do
    Map.merge(
      %{
        id: Chat.new_id(),
        kind: kind,
        user_id: socket.assigns.user_id,
        username: socket.assigns.username,
        admin: socket.assigns.admin,
        at: DateTime.utc_now()
      },
      fields
    )
  end

  defp valid_message?(text) do
    text != "" and String.length(text) <= @max_message_length
  end

  defp message_allowed?(socket) do
    RateLimiter.hit(:chat_message, socket.assigns.client_ip, @message_limit, @message_window) ==
      :ok
  end

  defp generate_user_id do
    :crypto.strong_rand_bytes(8) |> Base.url_encode64(padding: false) |> String.slice(0, 8)
  end

  defp mark_continuations(messages) do
    {result, _} =
      Enum.map_reduce(messages, nil, fn msg, prev_key ->
        key = group_key(msg)
        {Map.put(msg, :continuation, key != nil and key == prev_key), key}
      end)

    result
  end

  defp group_key(msg) do
    if Chat.kind(msg) == :message, do: msg.user_id
  end

  defp last_group_key([]), do: nil
  defp last_group_key(history), do: history |> List.last() |> group_key()

  defp entry_class(msg, user_id) do
    case Chat.kind(msg) do
      :message ->
        [
          "chat-message",
          if(msg.user_id == user_id, do: "chat-message-self", else: "chat-message-other"),
          msg[:continuation] && "chat-message-continuation"
        ]

      :ambient ->
        "chat-ambient"

      _ ->
        "chat-event"
    end
  end

  attr :msg, :map, required: true

  defp chat_entry(assigns) do
    assigns = assign(assigns, :kind, Chat.kind(assigns.msg))

    ~H"""
    <%= case @kind do %>
      <% :message -> %>
        <span
          :if={!@msg[:continuation]}
          class={["chat-message-username", @msg[:admin] && "chat-message-admin"]}
        >
          {@msg.username}
        </span>
        <span class="chat-message-text">{@msg.text}</span>
      <% :ambient -> %>
        {@msg.text}
        <.link navigate={@msg.link.path} class="chat-ambient-link">{@msg.link.title}</.link>
      <% :action -> %>
        <span class={["chat-event-name", @msg.admin && "chat-message-admin"]}>
          * {@msg.username}
        </span>
        {@msg.text}
      <% _ -> %>
        <span class="chat-event-muted">{@msg.text}</span>
    <% end %>
    """
  end
end
