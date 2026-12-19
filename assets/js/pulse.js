const subscribers = new Set();
let latest = null;
const unreadSubscribers = new Set();
let unread = 0;

function publish(stats) {
  latest = { ...latest, ...stats };
  subscribers.forEach((fn) => fn(latest));
}

export function joinPulse(liveSocket) {
  const channel = liveSocket.getSocket().channel("pulse", {});
  channel.on("stats", publish);
  channel.on("history", publish);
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

function setText(root, selector, value) {
  const el = root.querySelector(selector);
  if (el) el.textContent = value ?? "";
}

const count = new Intl.NumberFormat("en-US");
const date = new Intl.DateTimeFormat("en-US", {
  month: "short", day: "numeric", timeZone: "UTC",
});

// Use a linear scale unless a quarter of active days would fit in the
// bottom sixth of the plot. Adding one keeps zero visits at the baseline.
function visitScale(days) {
  const counts = days.map(({ visits }) => visits).filter(n => n > 0).sort((a, b) => a - b);
  const peak = counts.at(-1) ?? 1;
  const lowerQuartile = counts[Math.floor((counts.length - 1) / 4)] ?? 1;
  const logarithmic = peak > 6 * lowerQuartile;
  const scale = logarithmic ? Math.log1p : (value) => value;
  const maximum = scale(peak);
  return { logarithmic, percent: (visits) => 100 * (scale(visits) / maximum) };
}

function visitChart(root, signal) {
  const figure = root.querySelector("#visit-history");
  const bars = root.querySelector("#visit-bars");
  const slider = root.querySelector("#visit-day");
  const readout = root.querySelector("#visit-readout");
  const scaleLabel = root.querySelector("#visit-scale");
  let days = [];
  let active;

  function select(index) {
    if (!days.length || active === bars.children[index]) return;

    active?.removeAttribute("data-selected");
    active = bars.children[index];
    active.setAttribute("data-selected", "");
    slider.value = index;

    const day = days[index];
    const dayLabel = date.format(new Date(day.date));
    const label = index === days.length - 1 ? "Today" : dayLabel;
    const visits = count.format(day.visits) + (day.visits === 1 ? " visit" : " visits");
    readout.textContent = label + " · " + visits;
    slider.setAttribute("aria-valuetext", dayLabel + ", " + visits);
  }

  slider.addEventListener("input", () => select(slider.valueAsNumber), { signal });
  slider.addEventListener("pointermove", (event) => {
    if (event.pointerType !== "mouse" || event.buttons) return;
    const index = Math.floor(event.offsetX / slider.clientWidth * days.length);
    select(Math.min(days.length - 1, Math.max(0, index)));
  }, { signal });
  slider.addEventListener("pointerleave", (event) => {
    if (event.pointerType === "mouse") select(days.length - 1);
  }, { signal });
  slider.addEventListener("blur", () => select(days.length - 1), { signal });

  return (history) => {
    if (!history || history === days) return;
    const index = days.length === history.length ? slider.valueAsNumber : history.length - 1;
    days = history;
    figure.hidden = !days.length;
    if (!days.length) return;

    slider.max = days.length - 1;
    const scale = visitScale(days);
    scaleLabel.hidden = !scale.logarithmic;
    bars.replaceChildren(...days.map(({ visits }, i) => {
      const bar = document.createElement("span");
      if (visits === 0) bar.setAttribute("data-empty", "");
      bar.style.height = scale.percent(visits) + "%";
      bar.style.setProperty("--position", (i / slider.max * 100) + "%");
      return bar;
    }));
    select(index);
  };
}

export const SiteStats = {
  mounted() {
    this.controller = new AbortController();
    const updateChart = visitChart(this.el, this.controller.signal);
    this._render = (stats) => {
      setText(this.el, '[data-stat="online"]', Math.max(stats.online, 1));
      setText(this.el, '[data-stat="visits"]', stats.visits == null ? "—" : count.format(stats.visits));
      updateChart(stats.days);
    };
    subscribe(this._render);
  },
  destroyed() {
    this.controller.abort();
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
