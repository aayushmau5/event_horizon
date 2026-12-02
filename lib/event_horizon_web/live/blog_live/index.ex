defmodule EventHorizonWeb.BlogLive.Index do
  use EventHorizonWeb, :live_view
  import EventHorizonWeb.BlogComponents

  alias EventHorizon.Blog

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(
       page_title: "Blog | Aayush Sahu",
       all_tags: Blog.all_tags()
     )}
  end

  @impl true
  def handle_params(params, _url, socket) do
    search_query = params["q"] || ""
    selected_tag = params["t"] || ""

    # Use the optimized filter function from Blog context
    filtered_blogs =
      Blog.filter_articles(
        tag: selected_tag,
        search: search_query
      )

    {:noreply,
     socket
     |> assign(
       search_query: search_query,
       selected_tag: selected_tag,
       blogs_empty?: filtered_blogs == []
     )
     |> stream(:blogs, index_entries(filtered_blogs),
       reset: true,
       dom_id: &"blog-#{&1.article.slug}"
     )}
  end

  @impl true
  def handle_event("search", %{"query" => query}, socket) do
    {:noreply, update_url(socket, query, socket.assigns.selected_tag)}
  end

  @impl true
  def handle_event("select_tag", %{"tag" => tag}, socket) do
    {:noreply, update_url(socket, socket.assigns.search_query, tag)}
  end

  defp update_url(socket, query, tag) do
    params =
      %{}
      |> maybe_put("q", query)
      |> maybe_put("t", tag)

    push_patch(socket, to: ~p"/blog?#{params}")
  end

  defp index_entries(articles) do
    catalog = catalog_numbers()
    year_counts = Enum.frequencies_by(articles, & &1.date.year)

    {entries, _last_year} =
      articles
      |> Enum.with_index()
      |> Enum.map_reduce(nil, fn {article, position}, previous_year ->
        year = article.date.year

        entry = %{
          article: article,
          number: Map.fetch!(catalog, article.slug),
          position: position,
          year: year,
          year_count: Map.fetch!(year_counts, year),
          first_in_year?: year != previous_year
        }

        {entry, year}
      end)

    entries
  end

  defp catalog_numbers do
    articles = Blog.all_articles()
    total = length(articles)

    articles
    |> Enum.with_index()
    |> Map.new(fn {article, index} -> {article.slug, total - index} end)
  end

  defp maybe_put(map, _key, ""), do: map
  defp maybe_put(map, _key, nil), do: map
  defp maybe_put(map, key, value, default \\ nil)
  defp maybe_put(map, _key, value, value), do: map
  defp maybe_put(map, key, value, _default), do: Map.put(map, key, value)
end
