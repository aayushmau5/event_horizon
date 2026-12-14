---
title: "Perfect days"
description: "...of unemployment"
date: 2026-12-14T01:09:18.271688Z
tags: ["life"]
cover:
  image: "/images/blog/perfect-days-2026/cover.jpg"
  alt: "Perfect Days"
  caption: "Perfect Days"
draft: false
showToc: true
dynamic: false
---

Hello Internet!

If you don't [know](/blog/layoffs) [it](/blog/unemployment-log-1) [already](/blog/unemployment-log-002), I was laid off from my job 5 months ago (July 2026). A week ago, I started a new job. This blog is a reflection upon those 5 months (things I built, the job hunt, open source & life stuff).

Here we go!

# Stuff I learned and made

So during these 5 months, my free time went into building & learning things.

But why do these things at all? Shouldn't I be more focused on getting a job?

## The driving factor

I _love_ computers. The whole computer world is just amazing, and it feels great to be part of this "hacker" culture. The curiosity about old things, new things, people just arguing about tabs vs spaces (now they don't anymore) just shows how much they care.
It's the need to learn about things and see how they apply in the real world. The intersection between the virtual and physical worlds. Case in point: passing technical interviews because of my side projects validated my feelings, and it makes me a better engineer overall.

Overall: _I just love learning computer stuff._

## Projects

Here's a rundown of the projects I made.

1. [**Eva**](https://github.com/aayushmau5/eva): The first thing I worked on was [Eva](https://eva.aayushsahu.com), a coding harness in Elixir. I started it with the intention of learning about harnesses. It taught me a lot more than I ever expected about what harnesses are and how a harness works. I loved it.
    - As part of Eva, I also added support for extensions using distributed Elixir. I will write a separate post about Eva soon. 
    - Working on Eva gave me an intuition on how other harnesses roughly work, and how they might be solving certain problems (like context memory management, permissions, durability, etc.)
2. [**Bnana**](https://github.com/aayushmau5/bnana): It is a personal iOS app using [Mob](https://mobframework.com/) (an Elixir mobile framework). It contains a bunch of things I daily drive. For example, I have added a "Writing on the go" feature that I use for writing bits and pieces of a blog whenever I get struck by an idea. Bnana also has the ability to save links. I like to read blogs but I have _unlimited_ blogs to read, so I use Bnana to save them. And of course, Bnana is connected with Eva (running on an OCI instance) through an extension. Thus I use Eva to give me "incentives" to read certain blogs, like what I would learn out of a blog, why I should read it, etc. Then there's a reminder feature reminding me to do things (like water my plants every 3 days, go on a date, etc.). Another thing is I have connected this with [my dashboard](https://phoenix.aayushsahu.com/dashboard) to show this website's statistics on my home page through home widgets. I use this app almost daily.
4. [**Sidechain**](https://github.com/aayushmau5/sidechain): Sidechain is basically Erlang metrics -> OSC (Open Sound Control protocol) -> SuperCollider to make sounds out of BEAM metrics like process lifecycle, memory usage, etc. I started this project out of a desire to learn Erlang, so everything is hand-coded. I love how weird Erlang is.
6. [**Moonlet**](https://github.com/aayushmau5/moonlet): Moonlet started with a need for a live wallpaper app focused on minimal, non-intrusive, Metal-shader-based live wallpapers for macOS. It's written in Swift. It's purely written by Claude, but I know how the whole thing works, and have steered things according to my own needs.
7. [**Beamtown**](https://github.com/aayushmau5/beamtown): Beamtown is a val.town alternative that runs BEAM in your browser using [Popcorn](https://popcorn.swmansion.com). Beamtown is going to be a social coding platform where users can write Elixir/Erlang, share it with others, use code shared by others, or just talk with other BEAMs on the network. I have big plans for it, one of them being ATProto integration. It's still very much a WIP, and progressing slowly with a full-time job and other things.

Along with the projects I made, I also delved into things for which I haven't made a project yet...

## (tech) Stuff I learned

![Notebook](/images/blog/perfect-days-2026/handwritten-notes.jpg)

_I still write things down when learning._

1. I really like the [socratic-tutor](https://github.com/janestreet/agent_skills) method of learning. It's one of the best ways to learn about things deeply.
2. I learned about [Iroh](https://iroh.computer): how it works through relays, NAT, hole-punching. I dug deep into how routers work, what NAT is, and how hole-punching works, and what Iroh does with all these to provide peer-to-peer networking. Decentralised stuff is really fun.
3. Atproto: As part of exploring decentralised tech, I explored what Bluesky is made of, and how users can "own" their own data while participating with the rest of the internet. Learned about DID, PDS, Jetstream, Repository, Lexicon, XRPC etc.
4. TouchDesigner: I've always wanted to learn TouchDesigner to make audio-reactive animations, cool effects applied on photos and videos, face & hand recognition to do cool stuff. It's a node-based programming environment with a bunch of components pre-built.
5. OSC stuff: what Open Sound Control is, how I can control the timing of sounds, at a protocol level. Combined with SuperCollider, I was able to go from event -> OSC signal -> SuperCollider -> Sound.

While all of these were in the works, my usage of AI went up.

## AI

I also got a lot of room to experiment with AI on my own terms. This led me to find the right balance of where and how to use agents. Working on harnesses led me to believe we are still so early: LLMs feel like the sandworm from DUNE, and harnesses are the humans riding the sandworm.

I also developed this feeling of being more ambitious. Like with agents, I can do so much more, tackle problems that feel daunting when equipped with AI. It will be interesting to see what sort of things I work on/make next.

# Jobs

Meanwhile, I was job hunting, because a man's gotta earn, right? 

I gave a bunch of interviews and some of the things I learnt through side projects gave me some expertise that went into my job interview experience.

I got a total of 3 offers. I reached final-round interviews at around 5 companies. Here's how each went:

1. There was one startup that I joined and then left due to some personal reasons.
2. Another startup that involved a month-long work trial after which we parted ways. It didn't really align with my goals.
3. Then the MNC I've now joined.
4. There was another startup that involved just 1 interview with the founder, then they were ready to float the offer but I wasn't too interested in becoming an FDE right now so it kind of faded away.
5. Another startup with a role of "AI Harness Engineer" and I felt particularly proud of this because my experience with building Eva helped a lot. I was able to pass all the technical rounds, and it just gave me an "ego" boost. Building Eva taught me enough to know how we can engineer a harness, get around some problems and take it to the moon. Unfortunately, the role wasn't offered because of "budgeting" reasons.

While the job hunting was on, I was living my life through tech.

# "Real life" tech

Apart from learning about stuff, I also started getting in touch with and contributing to real-life things.

## Attended IndiaFOSS

I attended IndiaFOSS conf in September 2026. The conference was honestly very cool. I met a lot of cool folks: some doing creative stuff ([papercranelabs](https://www.papercranelab.com/)), some were fixing issues in India ([Bharat Digital](https://bharatdigital.org/)), some were all about data ownership x AI ([tiles](https://tiles.run)), some building atproto stuff ([tangled](https://tangled.org)). The conference opened my eyes; it made me realise there are more problems to solve. And these things aren't going to be solved by AI, but by people getting together and having a knack for building things to solve these problems.

I have a draft post about IndiaFOSS. I don't have any plans to publish it yet, but you can read the draft [here](https://github.com/aayushmau5/event_horizon/blob/main/priv/posts/indiafoss-2026.md).

IndiaFOSS reinvigorated my love for FOSS, not necessarily because of tech, but more because of the FOSS community and people who chose to show up. 

## Tattle

After IndiaFOSS, luckily, I got in touch with Denny from [tattle](https://tattle.co.in). There were some conversations about joining full-time but I felt it was better to become a part-time contributor as an Elixir developer. Tattle does some cool stuff around online civic-tech, and they use Elixir, so I was very keen on contributing in any way I could.

So far I have started contributing with code. For example: creating an Elixir style guide for tattle, setting up LiveView testing practices, setting up load tests for one of their products, integrating Oban with an Elixir project and a Python project.
I also started reviewing code, and guiding some of the developers in terms of code quality, and improvements.

I'm hoping to keep contributing to tattle, and be present in a bigger capacity, even with a full-time job.

## Volunteering

I got in touch with someone from [Zed.tells](https://zedtells.com). Zed.tells is a community-driven media and cultural platform based in Kinnaur, Himachal Pradesh, India. I offered up my skills on a voluntary basis and they were more than happy to let me join them to work on a project.

The project is based around archiving indigenous culture-based endangered oral languages around Kinnaur. The current idea is to build a digital archive of some sort, and integrate it with things to help teach folks about these languages. It's a months-long project, and I'm fairly amped up to see where it goes. 

Through IndiaFOSS, I also got to know about OpenSpeaks. OpenSpeaks works in a similar space related to archiving languages and teaching them. I was able to catch them and have a knowledge sharing session. They gave us a lot of pointers on what works and what doesn't. Their experience and their knowledge gave us a lot to think about how we can make our project better. See, it's all about the people :)

While I was focused on side projects, interviewing for jobs, and contributing to things, there were some things I neglected.

# Stuff I didn't learn

I don't regret how I spent these 5 months, but there are some things I wish I could've done.

## Things left unexplored

1. **LEAN + theorem proving:** I want to learn what goes into proving your system, since it's the new hype in the SDLC with AI. I'm particularly interested in what it brings to the table, and how proving actually works.
2. **GarageBand:** I have been very interested in making music since the beginning of my career, but I always get stuck with music theory. I have tried a lot of music tools like Ableton Live, and some code -> music languages like Strudel, Sonic Pi & SuperCollider. But I used GarageBand briefly, and it felt really easy to use after I dabbled with it for a while. So I'm hoping to make some small loops or full-blown music by next year. Also, my partner gifted me a steel tongue drum, so I'm looking forward to incorporating some IRL instruments into my tunes.
3. **Data ownership:** I believe user data must always belong to the user, and the silos we have created with software where things live in different places, and you don't actually own any of your data is a bad thing. Having learnt Atproto, I see how things can actually work this time. So I'm hoping to explore in this space further, and create software/layers of software, where users actually own their data and move it wherever they want.
5. **Durable execution engines:** Of course, it's the latest hype in the harness world with durable execution à la pi durable, long-running agents. So I want to deeply understand how durable execution agents work, learn about them and build a durable harness with Eva.

These are the ideas I have had, but didn't get enough time to explore. Now on to the things I didn't actually do because I didn't _want to_, but felt I should.

## Stuff I wish I could do

1. **Read more books:** I wish I could've picked up more books. I didn't finish any book at all. I started "There Is No Antimemetics Division" by qntm but I stopped halfway because I was more occupied with life. I do love reading books, but with my current state of mind, I wanted to enjoy the time off and do tech.
2. **Hit the gym:** This was a good time to hit the gym, and get back in shape. But, I was just more focused on this desire and drive to learn/build/contribute.
3. **Play more with my cat:** Of course, because every moment is less.

Honestly, there will always be things left unexplored, more things to learn, more things to make, but life goes on. 

On the topic of life, here's how my life went, apart from all the tech stuff.

# Life stuff

My life had a lot of ups and downs during these 5 months. I did grow a lot from these experiences, but I can still complain, right? Gone are the days of me being a stoic (like my cat).

## Tattoos

I got 2 tattoos. Why? I don't really know. I liked the idea of having a permanent thing on my body that I can look at, and feel inspired or that gives me a glimpse of my past and how far I have come, and what I have accomplished.

![Tattoo 1](/images/blog/perfect-days-2026/tattoo-esc.jpg)

![Tattoo 2](/images/blog/perfect-days-2026/tattoo-moon-stars.jpeg)

1. A cat beneath an "Escape" key. I have always found the idea of escapism cool. Escaping the world of these corporate structures, big cities, and things I don't particularly vibe with. When I feel stuck, I look at this tattoo, and feel that I can escape this, and do something that I actually want to do. Keeps me inspired.

2. Pixelated moon and stars. I love our nature, our universe. I find the moon inspiring, and it reminds me that we are so small, just a blip in the universe, and gives me a feeling that what I do should matter. Pixelated because I love computers, pixelated games/art, I love them. Ties into the sort of nerd I am :D

Apart from getting tattoos, I also had to get out of my comfort zone. One of my biggest comfort zones is the place I live in: my flat in Delhi-NCR. Life made me change places and forced me to get out of my comfort zone, thus landing me in Bangalore for a while.

## Bangalore

I was in Bangalore for over a month due to the work trial. That's how I attended IndiaFOSS btw. 

Some experiences with Bangalore:

- I really liked the weather. Being able to see the stars at night, those beautiful sunsets, a whole lot of trees & flowers, being able to breathe fresh air (compared to Delhi at least). I dig the place.
- Traffic was shitty. Oh my god, dawg. Traffic was hell. And the airport is so far from HSR Layout. Goddamn it was hell. Hopefully the metro situation makes it better, but honestly the people of India deserve so much better. Especially in places like Bangalore, the tech hub, and Delhi, the capital. Hopefully it gets better for everyone.
- Top Tech Culture in India. You gotta be there. There are a lot of people interested in building stuff. There's bad, and then there's good. A lot of meetups just happening randomly. I wanted to attend them all.
- Startups: I feel like the startup culture in Bangalore is kinda shitty. The culture has really changed with AI in the mix. Expectations of people have really heightened. Folks expect 5, sometimes 6, days of in-office work, working after hours, etc. Listen, I know startups need the passion, the effort, and the willingness to put your time in. But you can only do that when you actually care about the mission, and you don't really have a life outside of your work (I know it is mostly untrue but that's what I felt like, and some of my close friends share the same experience). Personally I wasn't particularly interested in the problem being solved at the startup I was trialing at, and it showed in my performance. And the fact that the demand was all-time high reminded me of the burnout phase I had during my time at my last job. However, I have seen that working on things you care about makes you give it your all, so the place I joined now gives me a sense of this.
- My partner's life and mine were very chaotic. Coincidentally my partner and I both had to travel to Bangalore at the same time, and we both had to get out of our comfort zones. The month in Bangalore was a little too chaotic for us, but we pulled through.
- Megatron's first flight & travel: We also took Megatron with us. Megatron had her first flight, she was a little bit scared but ultimately she was such a gentle baby. She actually liked being in new territory she could explore.

Apart from things happening in my life, I also had enough time to do some media consumption.

## Media consumption

Some media I consumed during this period.

- [Pluto](https://www.imdb.com/title/tt26737616/): This is an anime/animated series on Netflix. It's about AI behaving more like a human, and how you would wake up a superintelligence. It reminded me of Blade Runner and Akira. Highly recommend.
- You've got to watch [JoJo's Bizarre Adventure](https://www.imdb.com/title/tt2359704/).
- Got to catch these: Primetime (peak), Godzilla Minus Zero (peak), You Can See Everything (peak), The Odyssey (peak), Fargo (nice), Clayface (good), Spider-Man: Brand New Day (another Spider-Man peak).
- I don't really watch a lot of sitcoms, but I got hooked on Abbott Elementary. It is so darn funny, and I like the social commentary bits and pieces the show has.

So... that has been my life so far. What's next?

# How things move forward

Because of the things I did in these 5 months, I'm looking forward to seeing how things grow.

A seed has been sown. With tattle and the volunteering gig, I feel like I can find a way forward to deeply integrate myself with OSS again, meeting cool folks and solving interesting problems. 

This post is called "Perfect Days" because I had all the freedom and time to do things I wanted to do, according to my own needs, and (some) days were really perfect when I spent time building/learning/contributing to things I care about.

You, somewhere out there, let me tell you. There are bad days, and there are good days. Ultimately we pull through, and things work out sooner or later :)

_See you on the next one!_

Before you go, here's some Megatron tax:

![Megatron](/images/blog/perfect-days-2026/megatron.jpg)

![Megatron](/images/blog/perfect-days-2026/megatron-alt.jpg)
