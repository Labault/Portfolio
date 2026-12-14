#!/usr/bin/env bash
set -euo pipefail

# Cartes de partage par article : ce que voit LinkedIn quand on colle un lien.
#
# Le test lance le vrai build dans une copie jetable du depot, jamais dans le
# depot lui-meme : build.php reecrit index.html, le sitemap et les pages, et
# on ne veut ni diff parasite ni appel API (la copie n'emporte pas .env.local,
# et toutes les couvertures existent deja, donc aucune n'est a generer).
#
# Deux histoires :
#   1. Avec Chrome, chaque article a sa carte 1200x630, et sa page la declare.
#   2. Sans Chrome, le build passe quand meme et retombe sur la carte du site.
#
#     ./tests/share-cards.sh

cd "$(dirname "$0")/.."
readonly REPO="$PWD"
readonly SITE_CARD="https://labault.dev/og-image.jpg"

failures=0
fail() { echo "  ✗ $*"; failures=$((failures + 1)); }
pass() { echo "  ✓ $*"; }

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

fresh_copy() {
  rm -rf "$work/site"
  rsync -a --exclude .git --exclude .env.local --exclude assets/journal/og "$REPO/" "$work/site/"
}

slugs() {
  for f in "$work"/site/journal/_posts/*.md; do
    basename "$f" .md | sed -E 's/^[0-9]{4}-[0-9]{2}-[0-9]{2}-//'
  done
}

og_image_of() {
  sed -nE 's/.*<meta property="og:image" content="([^"]+)".*/\1/p' "$work/site/journal/$1/index.html"
}

echo "1. Avec Chrome : une carte par article"
fresh_copy
php "$work/site/build.php" >/dev/null 2>"$work/build.log" || { cat "$work/build.log"; fail "le build a echoue"; }
for slug in $(slugs); do
  card="assets/journal/og/$slug.jpg"
  expected="https://labault.dev/$card"
  actual="$(og_image_of "$slug")"
  [ "$actual" = "$expected" ] || { fail "$slug : og:image vaut '$actual', attendu '$expected'"; continue; }
  twitter="$(sed -nE 's/.*<meta name="twitter:image" content="([^"]+)".*/\1/p' "$work/site/journal/$slug/index.html")"
  [ "$twitter" = "$expected" ] || { fail "$slug : twitter:image vaut '$twitter'"; continue; }
  [ -f "$work/site/$card" ] || { fail "$slug : $card absente"; continue; }
  dims="$(magick identify -format '%m %wx%h' "$work/site/$card")"
  [ "$dims" = "JPEG 1200x630" ] || { fail "$slug : carte en $dims"; continue; }
  pass "$slug"
done

echo "2. Sans Chrome : le build passe et garde la carte du site"
fresh_copy
if CHROME=/nonexistent php "$work/site/build.php" >/dev/null 2>"$work/build.log"; then
  first=( $(slugs) )
  slug="${first[0]}"
  actual="$(og_image_of "$slug")"
  [ "$actual" = "$SITE_CARD" ] && pass "$slug retombe sur la carte du site" || fail "$slug : og:image vaut '$actual'"
  grep -q "carte de partage" "$work/build.log" && pass "le build le signale" || fail "aucun avertissement dans la sortie du build"
else
  cat "$work/build.log"
  fail "le build echoue sans Chrome"
fi

echo
[ "$failures" -eq 0 ] && { echo "OK"; exit 0; }
echo "$failures echec(s)"
exit 1
