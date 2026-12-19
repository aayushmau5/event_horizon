defmodule EventHorizonWeb.PageComponents do
  use Phoenix.Component
  use EventHorizonWeb, :verified_routes

  import EventHorizonWeb.CoreComponents, only: [icon: 1]
  import EventHorizonWeb.CommandBar, only: [show_command_bar: 1]
  import EventHorizonWeb.ThemeSwitcher, only: [theme_switcher: 1]

  attr :current_path, :string, default: ""

  def nav(assigns) do
    ~H"""
    <nav class="text-(--text-color)">
      <div class="navbarContainer">
        <%= if @current_path == "/" do %>
          <div class="navImageContainer">
            <div role="img" aria-label="Header photo" class="navImage"></div>
          </div>
        <% end %>
        <div class="navbarLinksContainer" id="navbar-links" phx-hook=".NavHover">
          <div class="navHoverPill"></div>
          <.link
            navigate="/"
            class={[
              "navLink",
              if(@current_path == "/", do: "navActive", else: "navShadow")
            ]}
          >
            Home
          </.link>
          <.link
            navigate="/blog"
            class={[
              "navLink",
              if(@current_path == "/blog", do: "navActive", else: "navShadow")
            ]}
          >
            Blog
          </.link>
          <.link
            navigate="/work"
            class={[
              "navLink",
              if(@current_path == "/work", do: "navActive", else: "navShadow")
            ]}
          >
            Work
          </.link>
          <.link
            navigate="/about"
            class={[
              "navLink",
              if(@current_path == "/about", do: "navActive", else: "navShadow")
            ]}
          >
            About
          </.link>
          <button
            type="button"
            class="kbar"
            phx-click={show_command_bar("command-bar")}
            aria-label="Open command bar"
          >
            <span class="kbarClick">⌘</span>
            <span class="kbarClick">K</span>
          </button>
        </div>
      </div>
    </nav>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".NavHover">
      export default {
        mounted() {
          this.pill = this.el.querySelector('.navHoverPill');
          this.links = this.el.querySelectorAll('.navLink');
          this.enabled = false;

          this.links.forEach(link => {
            link.addEventListener('mouseenter', () => {
              if (this.enabled) this.movePill(link);
            });
          });

          this.el.addEventListener('mousemove', () => {
            this.enabled = true;
          }, { once: true });

          this.el.addEventListener('mouseleave', () => this.hidePill());
        },

        movePill(link) {
          const containerRect = this.el.getBoundingClientRect();
          const linkRect = link.getBoundingClientRect();
          const padding = 8;

          this.pill.style.opacity = '1';
          this.pill.style.width = `${linkRect.width + padding * 2}px`;
          this.pill.style.height = `${linkRect.height + padding}px`;
          this.pill.style.left = `${linkRect.left - containerRect.left - padding}px`;
          this.pill.style.top = `${linkRect.top - containerRect.top - padding / 2}px`;
        },

        hidePill() {
          this.pill.style.opacity = '0';
        }
      }
    </script>
    """
  end

  attr :stats, :map, required: true

  defp site_stats(assigns) do
    ~H"""
    <section
      id="site-stats"
      aria-label="Site traffic"
      class="site-stats mx-auto my-4"
      phx-hook="SiteStats"
      phx-update="ignore"
    >
      <div class="flex flex-wrap items-center justify-between gap-2">
        <span class="inline-flex items-center gap-2">
          <span class="online-dot" aria-hidden="true"></span>
          <span data-stat="online">{max(@stats.online, 1)}</span> online
        </span>
        <a
          id="site-dashboard"
          class="group inline-flex items-center gap-2 hover:text-(--text-color) max-[400px]:gap-1"
          href="https://phoenix.aayushsahu.com/daily-dashboard"
          target="_blank"
          rel="noopener noreferrer"
        >
          <span data-stat="visits">{@stats.visits || "—"}</span>
          visits <.icon name="hero-arrow-up-right" class="size-3.5 group-hover:text-(--theme-one)" />
          <span class="sr-only">Open daily dashboard in a new tab</span>
        </a>
      </div>
      <figure id="visit-history" hidden>
        <div class="relative mt-3 mb-2">
          <div id="visit-bars" aria-hidden="true"></div>
          <input
            id="visit-day"
            type="range"
            min="0"
            aria-label="Daily visits over the last 30 days, UTC"
            aria-describedby="visit-period"
            class="absolute inset-0 h-full w-full cursor-crosshair opacity-0"
          />
        </div>
        <figcaption class="flex items-center justify-between gap-2">
          <span id="visit-period">
            <span class="max-[360px]:hidden">30 days</span><span class="min-[360px]:hidden">30d</span><span
              id="visit-scale"
              title="Logarithmic scale keeps quiet days visible next to spikes"
              hidden
            > · log<span class="max-[400px]:sr-only"> scale</span></span>
          </span>
          <span id="visit-readout"></span>
        </figcaption>
      </figure>
    </section>
    """
  end

  attr :socket, :any, default: nil

  def footer(assigns) do
    ~H"""
    <div class="footerContainer overflow-hidden pt-[7rem] pb-[2rem]">
      <div
        class="footerDotPattern"
        id="footer-waves"
        phx-hook="FooterWaves"
        phx-update="ignore"
        aria-hidden="true"
        data-animation="code"
      >
        <div class="footerDvdX">
          <div class="footerDvdY">
            <%!-- Logo: https://commons.wikimedia.org/wiki/File:DVD-Video_Logo.svg --%>
            <svg class="footerDvdLogo" viewBox="0 0 500 300" fill="currentColor" focusable="false">
              <path
                fill-rule="evenodd"
                clip-rule="evenodd"
                d="M469.9 212.1h-14.7l-.4 2.2h6.2l-2.2 17.3h2.6l2.3-17.3h5.7zM480.1 224.9l-3.1-12.8h-1.8l-6.7 19.5h2.2l5.4-15.1 3.1 15.1 8-15.1v15.1h2.6v-19.5h-2.6zM76.2 282.1 59 249.7H44.3l27.1 49.7h8.4l27.5-49.7H92.2zM141 275.4v24h13.3v-49.7H141zM285 299.4h36.8V291h-23v-13.3h21.7v-8.5h-21.7v-11h23v-8.5H285zM472 188.1c0-18.6-105.6-33.7-236-33.7S0 169.5 0 188.1s105.7 33.7 236 33.7 236-15 236-33.7zm-298.7.5c0-6.2 24.2-11.1 54.1-11.1s54 5 54 11-24.1 11.1-54 11.1-54-5-54-11zM392.3 249.5c-19.3 0-35 11.1-35 24.8s15.7 24.8 35 24.8 35-11 35-24.8c0-13.7-15.7-24.8-35-24.8zm0 40.6c-11.5 0-20.8-7-20.8-15.8 0-8.7 9.3-15.7 20.8-15.7s20.8 7 20.8 15.7-9.3 15.8-20.8 15.8zM214.8 249.7h-21v49.7h21s33.4 0 33.4-24.6-33.4-25-33.4-25zm-7 41.2v-32.7s26.2-1.7 26.2 16.5c0 18.1-26.1 16.2-26.1 16.2zM192 54.3a78 78 0 0 0-4-26.2h1.7L234.5 154 344.5 28h59.3S450 26.8 450 56.5s-38.4 41.2-63 41.2h-10.6l13.8-59.4h-48.3l-20.4 86.4h65.8c63 0 112.8-34.6 112.8-70.4C500 1.3 418.9.6 418.9.6h-102l-64.7 81.6L227 .6H43l-6.7 27.5h61.5c8.7.2 44 2.4 44 28.4 0 29.7-38.4 41.2-62.9 41.2H68.3L82 38.3H33.7l-20.4 86.4h65.8c63 0 112.8-34.6 112.8-70.4z"
              />
            </svg>
          </div>
        </div>
        <div id="footer-nyan-scene" class="footerNyanScene" aria-hidden="true">
          <div class="footerNyanRainbow">
            <div class="footerNyanRainbowTrack"></div>
          </div>
          <div class="footerNyanCat">
            <%!-- Geometry adapted from cristurm/nyan-cat; see assets/vendor/nyan-cat.LICENSE. --%>
            <svg
              class="footerNyanSprite"
              viewBox="0 0 34 22"
              shape-rendering="crispEdges"
              focusable="false"
            >
              <g class="footerNyanPaws">
                <path
                  fill="#000"
                  d="M5 16h4v4H7v1H4v-3h1zm5 0h4v5h-3v-1h-1zm10 0h4v5h-3v-1h-1zm6 0h4v5h-3v-1h-1z"
                />
                <path fill="#999" d="M5 18h3v2H5zm6 0h2v2h-2zm10 0h2v2h-2zm6 0h2v2h-2z" />
              </g>
              <g class="footerNyanTail">
                <path fill="#000" d="M1 7h3v1h1v1h1v1h3v4H6v-1H4v-1H3v-1H2V9H1z" />
                <path fill="#999" d="M2 8h1v1h1v1h1v1h3v2H6v-1H4v-1H3v-1H2z" />
              </g>
              <path fill="#000" d="M10 1h16v1h1v1h1v13h-1v1h-1v1H10v-1H9v-1H8V3h1V2h1z" />
              <path fill="#fc9" d="M10 2h16v1h1v13h-1v1H10v-1H9V3h1z" />
              <path fill="#f9f" d="M11 3h14v1h1v11h-1v1H11v-1h-1V4h1z" />
              <path
                fill="#f39"
                d="M12 5h1v1h-1zm5-1h1v1h-1zm3 0h1v1h-1zm-4 4h1v1h-1zm8-2h1v1h-1zm-11 4h1v1h-1zm4 1h1v1h-1zm-6 1h1v1h-1zm4 2h1v1h-1z"
              />
              <path
                fill="#000"
                d="M19 5h2v1h1v1h1v1h4V7h1V6h1V5h2v1h1v5h1v6h-1v1h-1v1H21v-1h-1v-1h-1v-1h-1v-6h1z"
              />
              <path
                fill="#999"
                d="M20 6h1v1h1v1h1v1h5V8h1V7h1V6h1v6h1v4h-1v1h-1v1h-9v-1h-1v-1h-1v-5h1z"
              />
              <path fill="#f99" d="M20 14h2v2h-2zm10 0h2v2h-2z" />
              <path
                fill="#000"
                d="M22 11h2v2h-2zm7 0h2v2h-2zm-3 2h1v1h-1zm-3 2h1v1h2v-1h1v1h2v-1h1v2h-7z"
              />
              <path fill="#fff" d="M22 11h1v1h-1zm7 0h1v1h-1z" />
            </svg>
          </div>
        </div>
      </div>
      <div class="footerContent">
        <div class="footerTop">
          <.theme_switcher />
        </div>
        <div
          id="footer-animation-controls"
          class="footerAnimationControls"
          phx-update="ignore"
          role="group"
          aria-label="Footer animation"
        >
          <span>Animation:</span>
          <button
            id="footer-animation-code"
            type="button"
            class="footerAnimationButton"
            data-footer-animation="code"
            aria-pressed="true"
          >
            <.icon name="hero-code-bracket" class="size-3.5" /> Code
          </button>
          <button
            id="footer-animation-dvd"
            type="button"
            class="footerAnimationButton"
            data-footer-animation="dvd"
            aria-pressed="false"
          >
            <.icon name="hero-play-circle" class="size-3.5" /> DVD
          </button>
          <button
            id="footer-animation-nyan"
            type="button"
            class="footerAnimationButton"
            data-footer-animation="nyan"
            aria-pressed="false"
          >
            <.icon name="hero-sparkles" class="size-3.5" /> Nyan Cat
          </button>
        </div>
        <div class="footerOthers">
          <div class="footerLinks">
            <div class="footerLinksColumn">
              <.link class="footerLink" navigate="/">
                Home
              </.link>
              <.link class="footerLink" navigate="/blog">
                Blog
              </.link>
              <.link class="footerLink" navigate="/about">
                About
              </.link>
              <.link class="footerLink" navigate="/links">
                Links
              </.link>
            </div>
            <div class="footerLinksColumn">
              <.link class="footerLink" navigate="/cluster">
                Cluster
              </.link>
              <.link class="footerLink" navigate="/contact">
                Contact
              </.link>
              <.link class="footerLink" navigate="/rss.xml">
                RSS
              </.link>
              <.link class="footerLink" navigate="/resume">
                Resume
              </.link>
            </div>
          </div>
        </div>

        <.site_stats :if={@socket} stats={EventHorizon.Pulse.snapshot()} />

        <div class="footerBadges">
          <img
            src={~p"/images/badges/elixir.svg"}
            alt="Powered by Elixir"
            width="88"
            height="31"
            loading="lazy"
          />
          <img
            src={~p"/images/badges/liveview.svg"}
            alt="Phoenix LiveView"
            width="88"
            height="31"
            loading="lazy"
          />
          <img
            src={~p"/images/badges/dark-mode.gif"}
            alt="Dark mode"
            width="88"
            height="31"
            loading="lazy"
          />
          <img
            src={~p"/images/badges/besteyes.gif"}
            alt="Best eyes"
            width="88"
            height="31"
            loading="lazy"
          />
          <img
            src={~p"/images/badges/theoldnet_but.gif"}
            alt="The Old Net"
            width="88"
            height="31"
            loading="lazy"
          />
          <img
            src={~p"/images/badges/button-devils.gif"}
            alt="Devils"
            width="88"
            height="31"
            loading="lazy"
          />
          <img
            src={~p"/images/badges/built_with_love.svg"}
            alt="Built with love"
            width="88"
            height="31"
            loading="lazy"
          />
        </div>
      </div>
    </div>
    """
  end

  attr :href, :string, required: true
  slot :inner_block, required: true

  def external_link(assigns) do
    ~H"""
    <a
      class="text-(--link-color) hover:underline inline-block w-fit"
      href={@href}
      target="_blank"
      rel="noreferrer"
    >
      {render_slot(@inner_block)}
    </a>
    """
  end

  attr :photo, :map, required: true
  attr :has_prev, :boolean, required: true
  attr :has_next, :boolean, required: true

  def photo_lightbox(assigns) do
    ~H"""
    <div
      id="photo-lightbox"
      phx-hook=".Lightbox"
      role="dialog"
      aria-modal="true"
      class="fixed inset-0 z-[1001] flex items-center justify-center bg-black/90 p-4 animate-fadeIn"
    >
      <button
        type="button"
        phx-click="close"
        aria-label="Close"
        data-autofocus
        class="absolute right-3 top-3 z-10 flex size-10 cursor-pointer items-center justify-center rounded-full text-gray-300 outline-none transition hover:bg-white/10 hover:text-white focus-visible:ring-2 focus-visible:ring-white/60"
      >
        <.icon name="hero-x-mark" class="size-6" />
      </button>

      <div phx-click-away="close" class="relative max-w-full">
        <figure class="m-0 flex min-w-0 flex-col items-center">
          <div class="relative overflow-hidden" style={lightbox_frame_style(@photo)}>
            <img
              src={@photo.thumb_url}
              alt=""
              aria-hidden="true"
              class="absolute inset-0 size-full object-cover blur-md"
            />
            <img
              id={"lightbox-photo-#{@photo.id}"}
              src={@photo.full_url}
              width={@photo.width}
              height={@photo.height}
              alt={@photo.caption || ""}
              class="relative block size-full object-contain"
            />
          </div>
          <figcaption class="mt-3 grid w-full grid-cols-[2.25rem_1fr_2.25rem] items-center gap-2 leading-7">
            <.photo_step_button :if={@has_prev} dir="prev" icon="hero-chevron-left" />
            <span :if={!@has_prev}></span>
            <div
              data-scroll-area
              class="max-h-[18dvh] min-w-0 overflow-y-auto overscroll-contain text-center"
            >
              <p
                :if={@photo.caption}
                class={[
                  "font-[Handwriting] text-white [overflow-wrap:anywhere]",
                  if(long_caption?(@photo.caption), do: "text-lg leading-6", else: "text-2xl")
                ]}
              >
                {@photo.caption}
              </p>
              <p class="text-sm text-gray-400">{place_and_date(@photo)}</p>
            </div>
            <.photo_step_button :if={@has_next} dir="next" icon="hero-chevron-right" />
          </figcaption>
        </figure>
      </div>

      <script :type={Phoenix.LiveView.ColocatedHook} name=".Lightbox">
        export default {
          mounted() {
            this.lockScroll()
            this.el.querySelector("[data-autofocus]")?.focus()

            this.onKeyDown = (e) => {
              if (e.key === "Escape") this.pushEvent("close", {})
              if (e.key === "ArrowRight") this.pushEvent("step", {dir: "next"})
              if (e.key === "ArrowLeft") this.pushEvent("step", {dir: "prev"})
            }

            this.onTouchStart = (e) => {
              if (e.target.closest("[data-scroll-area]")) return
              const touch = e.touches[0]
              this.touchStart = {x: touch.clientX, y: touch.clientY}
            }

            this.onTouchEnd = (e) => {
              if (!this.touchStart) return
              const touch = e.changedTouches[0]
              const dx = touch.clientX - this.touchStart.x
              const dy = touch.clientY - this.touchStart.y
              this.touchStart = null

              if (Math.abs(dx) > 50 && Math.abs(dx) > Math.abs(dy)) {
                this.pushEvent("step", {dir: dx < 0 ? "next" : "prev"})
              } else if (dy > 80 && Math.abs(dy) > Math.abs(dx)) {
                this.pushEvent("close", {})
              }
            }

            window.addEventListener("keydown", this.onKeyDown)
            this.el.addEventListener("touchstart", this.onTouchStart, {passive: true})
            this.el.addEventListener("touchend", this.onTouchEnd)
          },

          destroyed() {
            this.unlockScroll()
            window.removeEventListener("keydown", this.onKeyDown)
          },

          // Hiding the scrollbar widens the page, so pad the body by the
          // scrollbar's width to keep the content from shifting sideways.
          lockScroll() {
            const root = document.documentElement
            const body = document.body
            const scrollbarWidth = window.innerWidth - root.clientWidth

            this.previousOverflow = root.style.overflow
            this.previousPadding = body.style.paddingRight

            root.style.overflow = "hidden"
            if (scrollbarWidth > 0) {
              const padding = parseFloat(getComputedStyle(body).paddingRight) || 0
              body.style.paddingRight = `${padding + scrollbarWidth}px`
            }
          },

          unlockScroll() {
            document.documentElement.style.overflow = this.previousOverflow
            document.body.style.paddingRight = this.previousPadding
          }
        }
      </script>
    </div>
    """
  end

  attr :dir, :string, required: true
  attr :icon, :string, required: true

  defp photo_step_button(assigns) do
    ~H"""
    <button
      type="button"
      phx-click="step"
      phx-value-dir={@dir}
      aria-label={if @dir == "next", do: "Next photo", else: "Previous photo"}
      class="flex size-9 cursor-pointer items-center justify-center rounded-full text-gray-500 outline-none transition hover:bg-white/10 hover:text-white focus-visible:ring-2 focus-visible:ring-white/60"
    >
      <.icon name={@icon} class="size-5" />
    </button>
    """
  end

  defp lightbox_frame_style(%{width: w, height: h})
       when is_integer(w) and is_integer(h) and h > 0 do
    ratio = Float.round(w / h, 3)
    "aspect-ratio: #{w} / #{h}; width: min(100vw - 2rem, 72dvh * #{ratio})"
  end

  defp lightbox_frame_style(_photo), do: "width: min(100vw - 2rem, 72dvh)"

  defp long_caption?(caption), do: String.length(caption) > 140

  defp place_and_date(photo) do
    date = photo.taken_at && Calendar.strftime(photo.taken_at, "%b %-d, %Y")

    [photo.place, date]
    |> Enum.reject(&is_nil/1)
    |> Enum.join(" · ")
  end
end
