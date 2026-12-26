#!/usr/bin/env bash
# Android eklentilerini (AdMob, Play Billing, Bildirim) projeye kurar ve etkinleştirir.
# GitHub Actions'ta çalışır (GH_TOKEN gerekir). Yerelde: GH_TOKEN=$(gh auth token) bash tools/install_plugins.sh
# Bir eklentiyi elle vermek için ortam değişkeni: ADMOB_PLUGIN_URL, BILLING_PLUGIN_URL, NOTIFY_PLUGIN_URL (doğrudan .zip adresi)
# Zaten addons/<klasör> varsa o eklenti atlanır (editörden kurduysan dokunmaz).
set -euo pipefail
cd "$(dirname "$0")/.."
WORK=$(mktemp -d)

# ad | addons klasörü | URL değişkeni | aday depolar (sırayla denenir) | asset regex
PLUGINS=(
  "admob|addons/admob|ADMOB_PLUGIN_URL|poingstudios/godot-admob-plugin poingstudios/godot-admob-android|(?i)admob.*\\.zip"
  "billing|addons/GodotGooglePlayBilling|BILLING_PLUGIN_URL|godot-sdk-integrations/godot-google-play-billing godotengine/godot-google-play-billing|(?i)billing.*\\.zip|(?i)\\.zip"
  "notify|addons/NotificationSchedulerPlugin|NOTIFY_PLUGIN_URL|godot-mobile-plugins/godot-notification-scheduler cengiz-pz/godot-android-notification-scheduler-plugin|(?i)notif.*\\.zip"
)

fetch_zip() { # $1=ad $2=url_degiskeni $3=depolar $4=regex -> $WORK/$1.zip
  local url="${!2:-}"
  if [ -z "$url" ]; then
    for repo in $3; do
      echo "  [$1] $repo son sürüm aranıyor"
      url=$(gh api "repos/$repo/releases/latest" --jq '.assets[].browser_download_url' 2>/dev/null \
        | python3 -c "
import re,sys
rx=re.compile(sys.argv[1])
urls=[u.strip() for u in sys.stdin if u.strip().endswith('.zip')]
urls=[u for u in urls if not re.search(r'(?i)ios|source|iphone',u)]
m=[u for u in urls if rx.search(u.rsplit('/',1)[-1])] or urls
print(m[0] if m else '')" "$4" || true)
      [ -n "$url" ] && break
    done
  fi
  [ -n "$url" ] || return 1
  echo "  [$1] indiriliyor: $url"
  curl -fsSL -o "$WORK/$1.zip" "$url"
}

FAIL=0
for spec in "${PLUGINS[@]}"; do
  IFS='|' read -r name dir var repos rx _ <<<"$spec"
  # Zaten kurulu mu? (addons altında beklenen ya da benzer klasör)
  if [ -d "$dir" ]; then echo "[$name] $dir zaten var, atlandı"; continue; fi
  echo "[$name] kuruluyor"
  if ! fetch_zip "$name" "$var" "$repos" "$rx"; then
    echo "::error::[$name] eklenti paketi bulunamadı. ${var} değişkenine doğrudan .zip adresi ver (GitHub Variables) ya da eklentiyi Godot editöründen (AssetLib) kurup addons/ klasörünü repoya ekle."
    FAIL=1; continue
  fi
  rm -rf "$WORK/$name" && mkdir -p "$WORK/$name" && unzip -q "$WORK/$name.zip" -d "$WORK/$name"
  SRC=$(find "$WORK/$name" -maxdepth 3 -type d -name addons | head -1)
  if [ -z "$SRC" ]; then
    echo "::error::[$name] zip içinde 'addons' klasörü yok"; ls -R "$WORK/$name" | head -30; FAIL=1; continue
  fi
  mkdir -p addons && cp -r "$SRC"/. addons/
  echo "[$name] kuruldu: $(ls addons | tr '\n' ' ')"
done
[ "$FAIL" = 0 ] || exit 1

# plugin.cfg olan her eklentiyi project.godot'ta etkinleştir
python3 - <<'PY'
import glob, re
cfgs = sorted(glob.glob("addons/*/plugin.cfg"))
paths = ["res://" + c for c in cfgs]
p = open("project.godot").read()
m = re.search(r'\[editor_plugins\]\s*\nenabled=PackedStringArray\((.*?)\)', p, re.S)
cur = re.findall(r'"([^"]+)"', m.group(1)) if m else []
allp = cur + [x for x in paths if x not in cur]
line = 'enabled=PackedStringArray(' + ", ".join('"%s"' % x for x in allp) + ')'
if m:
    p = p[:m.start()] + '[editor_plugins]\n\n' + line + p[m.end():]
else:
    p += '\n[editor_plugins]\n\n' + line + '\n'
open("project.godot", "w").write(p)
print("Etkin eklentiler:", allp)
PY
