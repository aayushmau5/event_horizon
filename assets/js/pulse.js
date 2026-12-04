const subscribers = new Set();
let latest = null;
const unreadSubscribers = new Set();
let unread = 0;

function publish(stats) {
  latest = stats;
  subscribers.forEach((fn) => fn(stats));
}

export function joinPulse(liveSocket) {
  const channel = liveSocket.getSocket().channel("pulse", {});
  channel.on("stats", publish);
  channel.on("chat", () => {
    unread += 1;
    unreadSubscribers.forEach((fn) => fn(unread));
  });
  channel.join().receive("ok", publish);
}

function subscribe(fn) {
  subscribers.add(fn);
  if (latest) fn(latest);
}

function safeUrl(url) {
  return typeof url === "string" && url.startsWith("https://") ? url : "#";
}

function setText(root, selector, value) {
  const el = root.querySelector(selector);
  if (el) el.textContent = value ?? "";
}

function render(root, stats) {
  setText(root, '[data-stat="online"]', Math.max(stats.online, 1));
  setText(root, '[data-stat="visits"]', stats.visits);

  const nowPlaying = stats.now_playing;
  const link = root.querySelector("[data-np-link]");
  if (link) {
    link.href = nowPlaying ? safeUrl(nowPlaying.url) : "#";
    link.target = nowPlaying ? "_blank" : "";
  }
  root.querySelector("[data-np-idle]")?.classList.toggle("hidden", !!nowPlaying);
  root.querySelector("[data-np-playing]")?.classList.toggle("hidden", !nowPlaying);
  ["name", "artists", "album_name"].forEach((key) =>
    setText(root, `[data-np="${key}"]`, nowPlaying?.[key]),
  );
}

export const SiteStats = {
  mounted() {
    this._render = (stats) => render(this.el, stats);
    subscribe(this._render);
  },
  destroyed() {
    subscribers.delete(this._render);
  },
};

export const BlogStats = {
  mounted() {
    const render = (stats) => {
      setText(this.el, '[data-stat="viewers"]', Math.max(stats.viewers, 1));
      setText(this.el, '[data-stat="visits"]', stats.visits);
    };
    this.channel = this.liveSocket.getSocket().channel(`pulse:blog:${this.el.dataset.slug}`, {});
    this.channel.on("stats", render);
    this.channel.join().receive("ok", render);
  },
  destroyed() {
    this.channel?.leave();
  },
};

export const ChatUnread = {
  mounted() {
    this._render = (count) => {
      let badge = this.el.querySelector(".chat-unread-badge");
      if (!badge) {
        badge = document.createElement("span");
        badge.className = "chat-unread-badge";
        this.el.appendChild(badge);
      }
      badge.textContent = Math.min(count, 99);
    };
    unreadSubscribers.add(this._render);
    if (unread > 0) this._render(unread);
  },
  destroyed() {
    unreadSubscribers.delete(this._render);
  },
};
