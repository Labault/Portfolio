# labault.dev

My personal portfolio. Static HTML, zero JavaScript shipped, and the only
build tool involved is one I wrote myself.

**Live:** [labault.dev](https://labault.dev)

## Wait, why is this public?

Good question. Not so you can `git clone` it and ship it as your own (please
don't - see the [LICENSE](LICENSE), and also, have some self-respect). It's
public because the portfolio is a window, and this repo is the same window with
the curtains pulled all the way back: the commits, the structure, and the source
sitting right behind the polished front.

## The idea

A static site, built with plain HTML and CSS. No framework, no bundler, no
`npm install` that quietly downloads half of the internet and a node_modules
folder you could see from space. Just markup and a stylesheet, the way the
ancients intended.

The whole thing is dressed up as a fake browser window - a portfolio rendered
inside the browser it's already running in. Yes, it's a little meta. No, I will
not be apologizing for it.

The page itself is in French (it's aimed at French clients). The code, the
comments and this README are in English. If you open DevTools expecting
boilerplate, the comments left you a few things to find.

## About that "no build step"

The portfolio started as one page and two files. Then I added a journal, and a
journal that you feed by hand-editing `<article>` tags is a journal you abandon
by the third post. So there's now a build step. I'd rather be honest about it
than pretend.

Here's the part I'm not apologizing for either: it runs on *my* machine, never
on the server. It's a ~250-line PHP script I wrote, not a toolchain I rent. Its
single dependency is a Markdown parser, because writing my own would be a trap,
not a flex. And what ships is still plain HTML and CSS. **No build step in
production, and the one build tool is mine.** I like owning the whole chain,
from the Markdown to the VPS.

## Philosophy, or: why no JavaScript

The UI ships **zero** JavaScript. Not "a light framework". None.

The photo swap on hover? CSS. The blinking cursor, the pulsing "available" dot?
CSS. And since the v2, the parallax, the staggered reveals, the scroll progress
rail and the percentage counting up in the status bar? Also CSS, through
`animation-timeline: scroll()` and `view()`, with `@supports` for the browsers
that do not have them yet. Scroll-driven animations went Baseline in October
2026; the whole motion layer is 130 lines of stylesheet and not one byte of
runtime.

One honest caveat, since the claim deserves it: a 4 KB Umami tag does ship, for
self-hosted analytics. Nothing on the page depends on it. Block it and the site
behaves exactly the same, which is the actual point.

The newest thing to clear that bar is the share button, parked in the fake
address bar where real browsers keep theirs. Click the QR glyph next to the URL
and a panel opens: a code pointing at labault.dev, with Tibec's head in the
middle of it. It's a `<details>`, the same element the mobile menu already runs
on. Open it and the `<summary>` becomes the full-screen backdrop, so clicking
anywhere outside closes it, and the × in the corner is nothing but its
`::after`. A real `<dialog>` would do better - Escape, trapped focus, a locked
scroll - but it only opens from JavaScript, so it loses.

The code itself is a committed SVG, like every other illustration in `assets/`.
It was drawn once, outside the repo, with a throwaway install of
bacon/bacon-qr-code: the URL it encodes is never going to change, so renting a
permanent dependency for a one-off image would be a strange trade. Level H
correction, and the duck covers 21% of the width inside the 23% disc the file
leaves blank for it. It decodes to `https://labault.dev` with the duck on top,
checked rather than hoped.

The journal pages? Static HTML, generated once, then just sitting there. The old
dev proverb says *if it works, don't touch it* - turns out a lot of things work
without a 200 KB runtime.

## The look, v2

The first version was cream paper and terracotta: a printed page pretending to be
a browser window. The second one keeps the window and turns it into a console.
Cold slate field, one hot signal colour, a chrome bar that says `LIVE`, a status
bar pinned to the bottom of the viewport with the scroll position in it, and a
deploy log sitting under the hero.

The point is not that dark mode looks technical. The point is that the site
claims seven years of keeping production up, and a page that reads like something
*under observation* argues that better than a paragraph about it does. The
display serif stays, because the alternative is the four-thousandth green-on-black
terminal portfolio.

**Everything is a token.** `style.css` has exactly zero hardcoded colours outside
`:root` - the v1 had seventeen, including five card rules rewriting `--surface`
by hand while the token sat there unused. Change a value in `:root`, the whole
site follows, journal included. Every text/background pair in there clears WCAG AA,
and the ratio is written next to the value so the next person does not have to
guess.

**One knob for the motion.** `--amp` scales every travel on the page at once:
`1` is the shipped setting, `.5` halves it everywhere, `0` freezes the site
without breaking a layout. Mobile already runs lower. And one rule governs every
reveal: *it finishes while the element is still arriving, never while it is being
read.* Sounds obvious. It is also exactly the bug that shipped first - a paragraph
sat at half opacity the entire time it was on screen, because its range spanned
the whole viewport crossing.

**The deploy log is written by the build.** The three lines under the hero come
from `build.php`, between the `DEPLOY` markers: its own build time, the commit it
ran on, and the weight of the page it just wrote, measured on the final content.
The commit line always says `main`, because `deploy.sh` resets hard onto
`origin/main` and that is the ref the published page comes from whatever branch
it was built on; if git is unreachable the line is dropped rather than faked.

The sha beside it is one commit behind, and always will be. `build.php` reads
`HEAD`, so a build you then commit names the commit before the one shipping the
page. The alternative is printing a sha that does not exist yet, which is a
worse kind of wrong. Just don't let it drift further: edit `index.html` by hand
a few times without rebuilding and the line quietly starts naming a commit from
last week.

The third line is the one the build cannot fill. No request is issued at build
time, so `build.php` leaves the status pending and prints the only thing it can
vouch for locally, the weight of the page it just wrote. `deploy.sh` finishes
the sentence: it already curls the live URL after shipping, and now records the
code and the response time it actually measured. The next deploy resets the file
and fills it in again, so there is nothing to clean up, and a missing line or a
missing file only logs a warning - a cosmetic line never fails a deploy.

## The journal

The blog lives at [/journal](https://labault.dev/journal/). Each article is one
Markdown file in `journal/_posts/`. `build.php` turns each into its own static
page with a clean URL, draws its cover, builds the year-grouped index, drops the
latest few as teasers on the home page, and refreshes the sitemap. Per-article
`<title>`, meta description, Open Graph and JSON-LD come for free, so every entry
is its own front door for Google.

### Writing a new entry

1. Drop a Markdown file in `journal/_posts/`, named `YYYY-MM-DD-the-slug.md`.
   The date orders the list; the slug becomes the URL (`/journal/the-slug/`).
2. Give it front matter and a body. No `# H1` in the body - the template renders
   the title from the front matter:

   ```markdown
   ---
   title: A title that earns its click
   date: 2026-06-30
   description: One sentence. Doubles as the teaser, the meta description and the OG card.
   ---

   The body, in Markdown. Headings, code, lists, links, the usual.
   ```

3. Build it:

   ```bash
   composer install   # once: restores vendor/ (never deployed)
   php build.php       # generates a cover on first run, needs a key (see below)
   ```

4. Read the result, commit the generated HTML *and* the new cover, push. The
   deploy does the rest.

Two warnings the code already gives you, repeated here for the people who read
READMEs and not comments: don't hand-edit anything between the `JOURNAL:START`
and `JOURNAL:END` markers in `index.html`, nor between `DEPLOY:START` and
`DEPLOY:END` right under the hero (the build overwrites both), and don't edit the
generated `journal/**/index.html` files (edit the Markdown instead).

### The covers

Every article wears a bronze-medallion cover, one SVG per post in
`assets/journal/<slug>.svg`. You don't draw it and you don't reference it: on the
first build, if a post has no cover, `build.php` asks Claude for one and writes it
next to the others. After that it's a plain committed asset, served like any other
file. The build only calls out when a cover is missing, so a normal rebuild is
offline and free.

The house style (night-blue field, bronze coin, engraved emblem) lives in one
constant, `MEDALLION_BRIEF`, at the top of `build.php`. Edit it to move the whole
series at once; steer a single cover with an optional `illustration:` line in the
front matter (`illustration: a test tube holding a chip`). Set an explicit
`thumbnail:` and the build leaves it alone. To redraw: `php build.php --force` for
all, `php build.php --force=the-slug` for one.

It reads the key from a gitignored `.env.local` it loads on its own, so `php
build.php` just works:

```bash
# .env.local, never committed
ANTHROPIC_API_KEY=sk-ant-...
```

Prefer an `export ANTHROPIC_API_KEY=...` in `~/.zshrc`? That works too, and wins
over the file.

No key, no drama: existing covers stay put, and a new post without one falls back
to a serif monogram (the build says so). The request goes over plain curl, so this
buys a runtime, not a dependency, the Markdown parser is still the only line in
`composer.json`. And like the rest of the build, it runs on my machine, never the
server.

## The share card

The thing that shows up when someone drops the link in Slack. `og-image.svg` is
the source you edit; `og-image.jpg` is what the crawlers get, because nobody
renders an SVG `og:image`. The card is the site seen from outside: same fake
window, same chrome bar and `LIVE` badge, the portrait, the stack line. The v1
was cream paper and a cloud of tech logos, and the day the site went dark it
stopped describing the page it links to.

Edit the SVG, then rasterize it:

```bash
./render-og.sh
```

That is a script and not a line in this README because rasterizing is the
fiddly part. The card is set in DM Serif Display, which lives in `assets/fonts/`
and is not installed on the machine, so pointing anything at the SVG directly
renders the whole card in Times. The script wraps the SVG in an HTML page that
declares the woff2 files by absolute `file://` path, shoots it in headless
Chrome at 1200x630, encodes the JPEG, and writes nothing if the dimensions come
back wrong or a font is missing. It needs Chrome and ImageMagick; set `CHROME`
if yours lives somewhere else.

It is deterministic: run it on an untouched SVG and git sees no change. What it
cannot judge is whether the card *looks* right, so open the thing afterwards.

JPEG and not PNG because the card carries a photograph: the render Chrome hands
over is a 303 KB PNG, and the JPEG is 91. Somewhere around 300 KB is where some
chat apps quietly stop showing a preview at all, so the PNG sits exactly on the
line I would rather not be standing on. At quality 90 with no chroma subsampling
the JPEG measures 43 dB against it, which is past the point where you could tell
the two apart.

### One card per article

The site card describes me, which is the wrong thing to show under a link to an
article. So every article gets its own: the same window, opened on the article.
The URL bar holds its address, the left column its date and title, the right its
medallion. `journal/_templates/og-card.svg` is the template; `build.php` fills it
and hands it to `render-og.sh`, which takes a source and a target for exactly
this. The JPEG lands in `assets/journal/og/<slug>.jpg` and the page declares it
as its `og:image`.

Same contract as the covers: drawn on the first build, committed, reused after
that. A cover redrawn with `--force` redraws its card too. Edited a title after
the fact? Delete that JPEG and build again. No Chrome or ImageMagick on the
machine? The build says so, keeps going, and the page falls back to the site
card: a missing preview is not worth a failed build.

`./tests/share-cards.sh` checks both stories in a throwaway copy of the repo, so
it never rewrites the real pages and never calls the API.

## Stack

For a "no-dependency" site it has surprisingly strong opinions:

- **HTML** - semantic, accessible, and stubbornly framework-free
- **CSS** - custom properties, grid, a handful of keyframe animations
- **PHP** - `build.php`, the local journal generator, with one dependency:
  [league/commonmark](https://commonmark.thephpleague.com/) for Markdown
- **Fonts** - [Inter](https://rsms.me/inter/) for the body, DM Serif Display for
  the drama. Both self-hosted in `assets/fonts/`, four woff2 files, no CDN
- **Tech logos** - [devicon](https://devicon.dev/) served over jsDelivr

The only things that touch the network in the browser are the icon CDN and the
analytics tag. The fonts come from the same server as the page. Pull the plug and
the page still stands - it just loses its tech logos.

## What's in the box

```
.
├── index.html              # the home page (the journal teaser is injected here)
├── style.css               # the whole style. still one file.
├── build.php               # the journal generator. runs on my machine, never the server.
├── composer.json           # one dependency: league/commonmark
├── projets/
│   └── index.html          # the complete project archive
├── journal/
│   ├── _posts/             # articles in Markdown - the source you actually edit
│   ├── _templates/         # the shared shell, the list/article markup, the article card
│   ├── index.html          # generated: the journal index
│   └── <slug>/index.html   # generated: one folder per article, one clean URL
├── og-image.svg            # the social-share card (editable source)
├── og-image.jpg            # ...rasterized, because nobody renders SVG og:images
├── robots.txt              # crawlers welcome, mind the rugs
├── sitemap.xml             # regenerated by build.php
├── deploy.sh               # ships it, then asks the site if it's still breathing
├── render-og.sh            # rasterizes a share card (the site's or an article's), self-hosted fonts and all
├── assets/                 # illustrations, tech logos, the share QR, the article covers and cards
├── tests/                  # share-cards.sh: the build, run in a throwaway copy
├── favicon.png
├── portrait-*.jpg          # the two photos behind the hover swap
└── CV_*.pdf                # the formal version of all this
```

`vendor/` isn't in here: it's restored locally with `composer install` and never
deployed. The live site serves the committed HTML, nothing else.

## Deploying

Copy the files to a web root. Done. It currently lives on a VPS behind a shared
Caddy doing TLS and `file_server` - no build, no runtime, no "works on my
machine," because there's nothing to break between my machine and the server.
`deploy.sh` ships the files and then politely curls the live URL to confirm the
site is actually answering, instead of trusting that "the container is running"
means "the page loads." It has, on occasion, not meant that.

Because the whole directory is served statically, and the deploy leaves a full
git clone in it, everything that isn't the site would otherwise be reachable
over HTTP: `.git`, the generator, the Markdown, the templates, the scripts.
They're public in this repo anyway, but there's no reason to serve them. Until
December 2026 this README showed a fragment for it that had never reached the
server, and `/.git/config` answered 200.

The rule lives in the shared proxy config,
[`push-to-deploy/Caddyfile`](https://github.com/Labault/push-to-deploy/blob/main/Caddyfile),
in the `labault.dev` block. A new internal path goes there, not here: this
README used to carry its own copy, and that copy is exactly what drifted.

## The fine print

This isn't a starter template, and I'd rather you didn't treat it like one. The
code is here to be read, judged, and (ideally) appreciated - not forklifted.
The content, the photos, and the CV are mine; the [LICENSE](LICENSE) spells out
exactly what that means.

---

Made it to the bottom of the README? That's the same energy as reading the HTML
all the way down. People who do that tend to be the people I enjoy working with.
The contact details are one click away on the site - but here, have them anyway:

**Thibault Lafaurie** · backend dev, Clermont-Ferrand
[contact@labault.dev](mailto:contact@labault.dev) · [labault.dev](https://labault.dev) · [github.com/Labault](https://github.com/Labault)
