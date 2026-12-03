defmodule EventHorizonWeb.ThemeSwitcher do
  @moduledoc """
  Theme switcher component that allows users to change the website's color theme.
  Uses a colocated JS hook for client-side theme persistence via localStorage.
  """
  use Phoenix.Component

  alias EventHorizonWeb.Themes

  @doc """
  Renders the theme switcher UI with color swatches for each available theme.
  """
  def theme_switcher(assigns) do
    themes = Themes.list_themes()
    assigns = assign(assigns, themes: themes)

    ~H"""
    <div id="theme-switcher" phx-hook=".ThemeSwitcher" phx-update="ignore">
      <p class="theme-label">Theme:</p>
      <div class="theme-grid" role="radiogroup" aria-label="Theme selection">
        <button
          :for={theme <- @themes}
          type="button"
          class="theme-swatch"
          data-theme-id={theme.id}
          role="radio"
          aria-checked="false"
          aria-label={"#{theme.name} theme"}
          title={theme.name}
        >
          <div class="color-preview" style={"background-color: #{theme.background}"}>
            <div class="accent-stripe">
              <span :for={accent <- theme.accents} style={"background-color: #{accent}"}></span>
            </div>
            <div class="checkmark">
              <svg viewBox="0 0 24 24" fill="none">
                <path d="M5 13l4 4L19 7" stroke-linecap="round" stroke-linejoin="round" />
              </svg>
            </div>
          </div>
          <span class="theme-name">{theme.name}</span>
        </button>
      </div>
    </div>

    <script :type={Phoenix.LiveView.ColocatedHook} name=".ThemeSwitcher">
      export default {
        mounted() {
          this.themes = null;
          this.swatches = this.el.querySelectorAll('.theme-swatch');

          const savedTheme = localStorage.getItem('website-theme') || 'default-dark';
          this.markSelected(savedTheme);

          window.__themesPromise ||= fetch(window.__themesUrl)
            .then(response => response.json())
            .catch(error => {
              window.__themesPromise = null;
              throw error;
            });

          window.__themesPromise
            .then(themes => {
              this.themes = themes;
              this.applyTheme(localStorage.getItem('website-theme') || 'default-dark');
            })
            .catch(() => {});

          this.swatches.forEach(swatch => {
            swatch.addEventListener('click', () => {
              if (!this.themes) return;
              const themeId = swatch.dataset.themeId;
              this.applyTheme(themeId);
              localStorage.setItem('website-theme', themeId);
            });
          });
        },

        applyTheme(themeId) {
          const theme = this.themes.find(t => t.id === themeId) || this.themes[0];
          themeId = theme.id;

          for (const [key, value] of Object.entries(theme.variables)) {
            document.documentElement.style.setProperty(key, value);
          }

          localStorage.setItem(
            'website-theme-vars',
            JSON.stringify({ id: themeId, variables: theme.variables })
          );

          this.markSelected(themeId);

          // Dispatch event for background to update
          window.dispatchEvent(new CustomEvent('theme-changed', { detail: { themeId } }));
        },

        markSelected(themeId) {
          this.swatches.forEach(swatch => {
            const isSelected = swatch.dataset.themeId === themeId;
            swatch.classList.toggle('selected', isSelected);
            swatch.setAttribute('aria-checked', isSelected);
          });
        }
      }
    </script>
    """
  end
end
