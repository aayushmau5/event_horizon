defmodule EventHorizonWeb.HomeLive.Index do
  use EventHorizonWeb, :live_view

  alias EventHorizon.Blog

  @impl true
  def mount(_params, _session, socket) do
    recent_posts = Enum.map(Blog.recent_articles(4), &%{&1 | body: nil, toc: []})

    {:ok,
     socket
     |> assign(recent_posts: recent_posts)
     |> assign(blog_count: length(Blog.all_articles()))
     |> assign(page_title: "Aayush Kumar Sahu - Developer and Explorer")}
  end
end
