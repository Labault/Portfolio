#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

# Rasterise une carte de partage SVG en JPEG 1200x630.
#
#     ./render-og.sh                        # og-image.svg -> og-image.jpg
#     ./render-og.sh carte.svg carte.jpg    # une autre carte (build.php s'en sert
#                                           # pour celle de chaque article)
#
# Les chemins sont relatifs a la racine du depot, ou absolus.
#
# Pourquoi un script plutot qu'une commande dans le README : la carte est
# composee en DM Serif Display, qui vit dans assets/fonts/ et n'est pas
# installee sur la machine. Chrome ne la trouve donc pas en ouvrant le SVG
# directement, et sort la carte en Times. Il faut l'emballer dans un HTML qui
# declare les @font-face en file:// absolu. Ce wrapper se refait mal de tete,
# d'ou ce fichier.
#
# Le texte en chasse fixe, lui, utilise la pile systeme (ui-monospace, Menlo),
# exactement comme --font-mono dans style.css : le rendu est donc reproductible
# sur un Mac, pas ailleurs. C'est volontaire, la carte doit ressembler au site.

readonly SOURCE="${1:-og-image.svg}"
readonly TARGET="${2:-og-image.jpg}"
readonly WIDTH=1200
readonly HEIGHT=630
readonly QUALITY=90

# Au-dela, certaines messageries cessent d'afficher l'apercu. Le PNG que Chrome
# rend est juste au-dessus, le JPEG trois fois en dessous : la marge est reelle,
# mais une photo plus claire ou plus detaillee la mangerait.
readonly MAX_BYTES=300000

CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"

log()  { echo "[$(date '+%T')] [og] $*"; }
die()  { log "ÉCHEC : $* ✗"; exit 1; }

[ -f "$SOURCE" ]                 || die "$SOURCE introuvable"
[ -x "$CHROME" ]                 || die "Chrome introuvable ($CHROME), surcharger avec CHROME=/chemin/vers/chrome"
command -v magick >/dev/null     || die "ImageMagick introuvable (brew install imagemagick)"

fonts="$PWD/assets/fonts"
for f in dm-serif-display-latin-400-normal dm-serif-display-latin-400-italic inter-latin-wght-normal; do
  [ -f "$fonts/$f.woff2" ] || die "police manquante : assets/fonts/$f.woff2"
done

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# Le wrapper : les @font-face, puis le SVG tel quel. Rien d'autre, surtout pas
# de marge ni de scrollbar, le screenshot fait exactement la fenetre.
cat > "$work/wrapper.html" <<HTML
<!DOCTYPE html><meta charset="utf-8"><style>
@font-face { font-family:'DM Serif Display'; src:url('file://$fonts/dm-serif-display-latin-400-normal.woff2') format('woff2'); font-style:normal; font-display:block; }
@font-face { font-family:'DM Serif Display'; src:url('file://$fonts/dm-serif-display-latin-400-italic.woff2') format('woff2'); font-style:italic; font-display:block; }
@font-face { font-family:'Inter'; src:url('file://$fonts/inter-latin-wght-normal.woff2') format('woff2'); font-weight:400 600; font-display:block; }
html, body { margin:0; padding:0; width:${WIDTH}px; height:${HEIGHT}px; overflow:hidden; }
svg { display:block; }
</style>
HTML
cat "$SOURCE" >> "$work/wrapper.html"

# font-display:block dans le wrapper : Chrome attend la police au lieu de
# photographier un repli. Sans ca, un rendu sur deux sort en Times.
log "Rendu Chrome → ${WIDTH}x${HEIGHT}"
"$CHROME" \
  --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
  --window-size="${WIDTH},${HEIGHT}" --screenshot="$work/card.png" \
  --default-background-color=00000000 "file://$work/wrapper.html" 2>/dev/null \
  || die "Chrome n'a pas rendu la page"

[ -s "$work/card.png" ] || die "Chrome n'a rien ecrit"

# -sampling-factor 4:4:4 : pas de sous-echantillonnage de la chrominance. Le
# terracotta sur ardoise est du rouge sature sur fond sombre, exactement ce que
# le 4:2:0 transforme en bouillie autour des lettres.
log "Encodage JPEG qualité $QUALITY"
magick "$work/card.png" -strip -quality "$QUALITY" -sampling-factor 4:4:4 "$work/card.jpg"

dims="$(magick identify -format '%wx%h' "$work/card.jpg")"
[ "$dims" = "${WIDTH}x${HEIGHT}" ] || die "dimensions inattendues : $dims"

bytes="$(wc -c < "$work/card.jpg" | tr -d ' ')"
if [ "$bytes" -gt "$MAX_BYTES" ]; then
  log "AVERTISSEMENT : ${bytes} octets, au-dela des ${MAX_BYTES} ou l'apercu commence a sauter"
fi

before=0
[ -f "$TARGET" ] && before="$(wc -c < "$TARGET" | tr -d ' ')"
mv "$work/card.jpg" "$TARGET"

log "$TARGET écrit ✓ ($dims, ${bytes} octets, avant : ${before})"
log "Relire la carte avant de commiter : un rendu sans police ne plante pas, il est juste moche"
