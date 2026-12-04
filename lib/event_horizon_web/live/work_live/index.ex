defmodule EventHorizonWeb.WorkLive.Index do
  use EventHorizonWeb, :live_view

  @experience [
    %{
      role: "Software Engineer",
      company: "Tractable",
      url: "https://tractable.ai/",
      from: "May 2025",
      to: "June 2026",
      short: "1y 2m"
    },
    %{
      role: "Founding Software Engineer (Full-Stack)",
      company: "Beatoven.ai",
      url: "https://beatoven.ai/",
      from: "June 2023",
      to: "April 2025",
      short: "1y 11m"
    },
    %{
      role: "Full-Stack Intern",
      company: "Beatoven.ai",
      url: "https://beatoven.ai/",
      from: "April 2022",
      to: "May 2023",
      short: "1y 2m"
    },
    %{
      role: "Full-Stack Developer Intern",
      company: "Basic Roots Consulting",
      url: "https://basicroots.in/",
      from: "June 2021",
      to: "December 2021",
      short: "7m"
    },
    %{
      role: "Google Summer of Code Mentee",
      company: "AsyncAPI",
      url: "https://www.asyncapi.com/",
      from: "May 2021",
      to: "August 2021",
      short: "4m"
    }
  ]

  @projects [
    %{
      name: "Eva",
      description: "A coding agent harness built in Elixir.",
      stack: ["Elixir"],
      source_link: "https://github.com/aayushmau5/eva",
      demo_link: "https://eva.aayushsahu.com/",
      wip: true
    },
    %{
      name: "Beamtown",
      description: "A platform for social coding using Elixir.",
      stack: ["Wasm", "Elixir"],
      source_link: "https://github.com/aayushmau5/beamtown",
      wip: true
    },
    %{
      name: "Moonlet",
      description: "A macOS menu bar app for live wallpapers with ambient music.",
      stack: ["Swift", "macOS"],
      source_link: "https://github.com/aayushmau5/moonlet",
      demo_link: "https://github.com/aayushmau5/moonlet/releases/latest"
    },
    %{
      name: "Sidechain",
      description: "Hear your BEAM. Turns BEAM metrics into sound and visuals over OSC.",
      stack: ["Erlang", "SuperCollider"],
      source_link: "https://github.com/aayushmau5/sidechain"
    },
    %{
      name: "Bnana",
      description: "A personal iOS app built with Elixir and Mob.",
      stack: ["Elixir", "Mob"],
      source_link: "https://github.com/aayushmau5/bnana"
    },
    %{
      name: "Taburei",
      description: "A browser extension to manage and store tab clutter and restore them.",
      stack: ["Browser extension"],
      source_link: "https://github.com/osdc/TabuRei",
      demo_link: "https://addons.mozilla.org/en-US/firefox/addon/taburei/"
    },
    %{
      name: "aayushsahu.com",
      description: "My personal website. Built with NextJS.",
      stack: ["NextJS"],
      source_link: "https://www.github.com/aayushmau5/aayushsahu.com",
      demo_link: "https://www.aayushsahu.com"
    },
    %{
      name: "Battleship",
      description: "Battleship game made using Elixir & Phoenix framework.",
      stack: ["Elixir", "Phoenix"],
      source_link: "https://www.github.com/aayushmau5/battleship",
      demo_link: "https://aayush-battleship.fly.dev/"
    },
    %{
      name: "Blog Project",
      description: "A multi-user blog website made using React and NodeJS.",
      stack: ["React", "NodeJS"],
      source_link: "https://github.com/aayushmau5/blog-frontend",
      dead: true
    },
    %{
      name: "Projman",
      description: "A CLI project manager made using TypeScript and NodeJS.",
      stack: ["TypeScript", "NodeJS"],
      source_link: "https://github.com/aayushmau5/projman",
      dead: true
    },
    %{
      name: "Members Only",
      description: "A private members only board made using EJS, Express & MongoDB.",
      stack: ["EJS", "Express", "MongoDB"],
      source_link: "https://github.com/aayushmau5/members-only",
      dead: true
    },
    %{
      name: "CV Generator",
      description: "A CV generator made using React and Headless Chrome backend in express.",
      stack: ["React", "Express", "Headless Chrome"],
      source_link: "https://github.com/aayushmau5/cv-generator",
      dead: true
    }
  ]

  @skills [
    %{
      label: "Frontend",
      items: [
        "HTML",
        "CSS",
        "JavaScript",
        "TypeScript",
        "React",
        "NextJS",
        "Svelte",
        "Phoenix"
      ]
    },
    %{
      label: "Backend",
      items: [
        "Elixir",
        "Erlang",
        "NodeJS",
        "Deno",
        "Python",
        "GraphQL",
        "Postgres",
        "MongoDB"
      ]
    },
    %{
      label: "Tools",
      items: [
        "Git",
        "Vim",
        "VSCode",
        "Linux",
        "Figma",
        "Docker",
        "AWS"
      ]
    },
    %{
      label: "Familiar with",
      items: [
        "Rust",
        "Go"
      ]
    }
  ]

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     assign(socket,
       page_title: "Work | Aayush Sahu",
       experience: @experience,
       projects: @projects,
       skills: @skills
     )}
  end

  attr :title, :string, required: true
  attr :count, :string, required: true

  def work_heading(assigns) do
    ~H"""
    <div class="catalogYear work-heading">
      <b>{@title}</b>
      <span class="catalogRule"></span>
      <span class="catalogCount">{@count}</span>
    </div>
    """
  end

  defp pad(index), do: index |> Integer.to_string() |> String.pad_leading(2, "0")
end
