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

    visible_slugs =
      [tag: selected_tag, search: search_query]
      |> Blog.filter_articles()
      |> MapSet.new(& &1.slug)

    {:noreply,
     socket
     |> assign(
       search_query: search_query,
       selected_tag: selected_tag,
       blogs_empty?: MapSet.size(visible_slugs) == 0
     )
     |> stream(:blogs, index_entries(Blog.all_articles(), visible_slugs),
       reset: true,
       dom_id: &"blog-#{&1.article.slug}"
     )}
  end

  defp index_entries(articles, visible_slugs) do
    catalog = catalog_numbers()

    year_counts =
      articles
      |> Enum.filter(&MapSet.member?(visible_slugs, &1.slug))
      |> Enum.frequencies_by(& &1.date.year)

    {entries, _acc} =
      Enum.map_reduce(articles, {nil, 0}, fn article, {previous_year, position} ->
        year = article.date.year
        visible? = MapSet.member?(visible_slugs, article.slug)

        entry = %{
          article: article,
          number: Map.fetch!(catalog, article.slug),
          position: position,
          year: year,
          year_count: Map.get(year_counts, year, 0),
          first_in_year?: visible? and year != previous_year,
          visible?: visible?
        }

        if visible?, do: {entry, {year, position + 1}}, else: {entry, {previous_year, position}}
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
end
