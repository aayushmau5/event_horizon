// If you want to use Phoenix channels, run `mix help phx.gen.channel`
// to get started and then uncomment the line below.
// import "./user_socket.js"

// You can include dependencies in two ways.
//
// The simplest option is to put them in assets/vendor and
// import them using relative paths:
//
//     import "../vendor/some-package.js"
//
// Alternatively, you can `npm install some-package --prefix assets` and import
// them using a path starting with the package name:
//
//     import "some-package"
//
// If you have dependencies that try to import CSS, esbuild will generate a separate `app.css` file.
// To load it, simply add a second `<link>` to your `root.html.heex` file.

// Include phoenix_html to handle method=PUT/DELETE in forms and buttons.
import "phoenix_html";
// Establish Phoenix Socket and LiveView configuration.
import { Socket } from "phoenix";
import { LiveSocket } from "phoenix_live_view";
import { hooks as colocatedHooks } from "phoenix-colocated/event_horizon";
import topbar from "../vendor/topbar";
import { Tilt } from "./hooks/tilt";
import { FooterWaves } from "./hooks/footer_waves";
import { BlogStats, ChatUnread, joinPulse, SiteStats } from "./pulse";

const ResetForm = {
  mounted() {
    this.handleEvent("reset-form", ({ id }) => {
      if (this.el.id === id) {
        this.el.reset();
      }
    });
  },
};

const OVERLAYS_KEY = "enabled_overlays";

function enabledOverlays() {
  try {
    const overlays = JSON.parse(localStorage.getItem(OVERLAYS_KEY));
    return Array.isArray(overlays) ? overlays : [];
  } catch {
    return [];
  }
}

window.addEventListener("overlay:enable", ({ detail }) => {
  const overlays = new Set(enabledOverlays());
  overlays.add(detail.name);
  localStorage.setItem(OVERLAYS_KEY, JSON.stringify([...overlays]));
  sessionStorage.setItem("overlay_autoopen", detail.name);
});

const csrfToken = document
  .querySelector("meta[name='csrf-token']")
  .getAttribute("content");
const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: () => ({ _csrf_token: csrfToken, overlays: enabledOverlays() }),
  hooks: { ...colocatedHooks, ResetForm, Tilt, FooterWaves, SiteStats, BlogStats, ChatUnread },
});

// Show progress bar on live navigation and form submits
function getThemeColors() {
  const computedStyles = window.getComputedStyle(document.body);
  return {
    0: computedStyles.getPropertyValue("--theme-one").trim(),
    ".25": computedStyles.getPropertyValue("--theme-one").trim(),
    ".50": computedStyles.getPropertyValue("--theme-two").trim(),
    ".75": computedStyles.getPropertyValue("--theme-three").trim(),
    "1.0": computedStyles.getPropertyValue("--theme-four").trim(),
  };
}

topbar.config({ barColors: getThemeColors() });
window.addEventListener("phx:page-loading-start", (_info) => topbar.show(500));
window.addEventListener("phx:page-loading-stop", (_info) => topbar.hide());

window.addEventListener("phx:navigate", ({ detail }) => {
  document.documentElement.dataset.historyNav = detail.pop ? "true" : "false";
});

// Update topbar colors when theme changes
window.addEventListener("theme-changed", () => {
  topbar.config({ barColors: getThemeColors() });
});

// connect if there are any LiveViews on the page
liveSocket.connect();
joinPulse(liveSocket);

// expose liveSocket on window for web console debug logs and latency simulation:
// >> liveSocket.enableDebug()
// >> liveSocket.enableLatencySim(1000)  // enabled for duration of browser session
// >> liveSocket.disableLatencySim()
window.liveSocket = liveSocket;

// The lines below enable quality of life phoenix_live_reload
// development features:
//
//     1. stream server logs to the browser console
//     2. click on elements to jump to their definitions in your code editor
//
if (process.env.NODE_ENV === "development") {
  window.addEventListener(
    "phx:live_reload:attached",
    ({ detail: reloader }) => {
      // Enable server log streaming to client.
      // Disable with reloader.disableServerLogs()
      reloader.enableServerLogs();

      // Open configured PLUG_EDITOR at file:line of the clicked element's HEEx component
      //
      //   * click with "c" key pressed to open at caller location
      //   * click with "d" key pressed to open at function component definition location
      let keyDown;
      window.addEventListener("keydown", (e) => (keyDown = e.key));
      window.addEventListener("keyup", (_e) => (keyDown = null));
      window.addEventListener(
        "click",
        (e) => {
          if (keyDown === "c") {
            e.preventDefault();
            e.stopImmediatePropagation();
            reloader.openEditorAtCaller(e.target);
          } else if (keyDown === "d") {
            e.preventDefault();
            e.stopImmediatePropagation();
            reloader.openEditorAtDef(e.target);
          }
        },
        true,
      );

      window.liveReloader = reloader;
    },
  );
}
