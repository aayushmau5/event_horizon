defmodule EventHorizonWeb.BlogLive.Show do
  use EventHorizonWeb, :live_view
  import EventHorizonWeb.BlogComponents

  alias EventHorizon.Blog.Article
  alias EventHorizon.Pulse
  alias EventHorizon.PubSubContract
  alias EventHorizon.RateLimiter
  alias EhaPubsubMessages.Analytics.{BlogLike, BlogComment}

  @pubsub EventHorizon.PubSub
  @max_author_length 50
  @max_comment_length 2000
  @comment_limit 5
  @comment_window :timer.minutes(10)
  @like_window :timer.hours(24)

  @impl true
  def mount(%{"slug" => slug}, session, socket) do
    case EventHorizon.Blog.get_blog(String.downcase(slug)) do
      nil ->
        {:ok, push_navigate(socket, to: "/not-found")}

      post ->
        socket =
          socket
          |> assign(:client_ip, EventHorizon.ClientIP.from_session(session))
          |> setup_analytics(post)

        adjacent_posts =
          post.slug
          |> EventHorizon.Blog.get_adjacent_articles()
          |> Map.new(fn {direction, article} -> {direction, without_body(article)} end)

        {:ok,
         socket
         |> assign(post: post, adjacent_posts: adjacent_posts, page_title: post.title)
         |> SEO.assign(post)}
    end
  end

  defp setup_analytics(socket, post) do
    if connected?(socket) do
      Phoenix.PubSub.subscribe(@pubsub, Pulse.blog_content_topic(post.slug))
    end

    blog = Pulse.blog(post.slug)

    assign(socket,
      blog_live: Pulse.blog_live(post.slug),
      stats: %{likes: blog.likes, comments: blog.comments, has_liked: false}
    )
  end

  @impl true
  def handle_info({:blog_content, content}, socket) do
    {:noreply, assign(socket, :stats, Map.merge(socket.assigns.stats, content))}
  end

  def handle_info(_msg, socket), do: {:noreply, socket}

  @impl true
  def handle_event("like", _params, %{assigns: %{stats: %{has_liked: true}}} = socket) do
    {:noreply, socket}
  end

  def handle_event("like", _params, socket) do
    slug = socket.assigns.post.slug

    if RateLimiter.hit({:blog_like, slug}, socket.assigns.client_ip, 1, @like_window) == :ok do
      PubSubContract.publish!(@pubsub, BlogLike.new!(slug: slug))
    end

    {:noreply, assign(socket, stats: %{socket.assigns.stats | has_liked: true})}
  end

  def handle_event("send_comment", params, socket) do
    author = normalize_author(Map.get(params, "author", ""))
    content = Map.get(params, "content", "")

    socket =
      if comment_allowed?(socket, content) do
        msg = BlogComment.new!(slug: socket.assigns.post.slug, author: author, content: content)
        PubSubContract.publish!(@pubsub, msg)
        push_event(socket, "reset-form", %{id: "comment-form"})
      else
        socket
      end

    {:noreply, socket}
  end

  def handle_event("send_reply", params, socket) do
    author = normalize_author(Map.get(params, "author", ""))
    content = Map.get(params, "content", "")
    parent_id = Map.get(params, "parent_id")

    socket =
      if comment_allowed?(socket, content) do
        msg =
          BlogComment.new!(
            slug: socket.assigns.post.slug,
            author: author,
            content: content,
            parent_id: parent_id
          )

        PubSubContract.publish!(@pubsub, msg)
        push_event(socket, "reset-form", %{id: "reply-form-#{parent_id}"})
      else
        socket
      end

    {:noreply, socket}
  end

  defp without_body(nil), do: nil
  defp without_body(article), do: %{article | body: nil, toc: []}

  defp normalize_author(author) when is_binary(author) do
    case String.trim(author) do
      "" -> "Anonymous"
      trimmed -> String.slice(trimmed, 0, @max_author_length)
    end
  end

  defp normalize_author(_), do: "Anonymous"

  defp comment_allowed?(socket, content) do
    valid_comment?(content) and
      RateLimiter.hit(:blog_comment, socket.assigns.client_ip, @comment_limit, @comment_window) ==
        :ok
  end

  defp valid_comment?(content) when is_binary(content) do
    String.trim(content) != "" and String.length(content) <= @max_comment_length
  end

  defp valid_comment?(_content), do: false
end
