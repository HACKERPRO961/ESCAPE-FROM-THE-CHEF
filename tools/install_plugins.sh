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
  "admob|addons/admob|ADMOB_PLUGIN_URL|poingstudios/godot-admob-plugin|(?i)^poing.*admob.*\\.zip$"
  "billing|addons/GodotGooglePlayBilling|BILLING_PLUGIN_URL|godot-sdk-integrations/godot-google-play-billing godotengine/godot-google-play-billing|(?i)^godot-?google-?play-?billing\\.zip$"
  "notify|addons/NotificationSchedulerPlugin|NOTIFY_PLUGIN_URL|godot-mobile-plugins/godot-notification-scheduler cengiz-pz/godot-android-notification-scheduler-plugin|(?i)^NotificationSchedulerPlugin-Android-v[0-9.]+\\.zip$"
)

list_assets() { # $1=depo $2=stable|all -> son 15 sürümün asset adresleri (yeniden eskiye)
  local f='select(.draft==false)'
  [ "${2:-all}" = stable ] && f='select(.draft==false and .prerelease==false)'
  gh api "repos/$1/releases?per_page=15" --jq ".[] | $f | .assets[].browser_download_url" 2>&1 || true
}

# AdMob: Android ikililerini "android-template-v<godot>.zip" olarak aynı sürümden indirir; bu yüzden
# kullandığımız Godot sürümü için şablonu olan (tercihen kararlı) sürümü seç.
pick_admob_url() {
  local gv="${GODOT_VERSION:-4.8}"; gv="${gv%.stable}"
  gh api "repos/poingstudios/godot-admob-plugin/releases?per_page=30" 2>/dev/null | python3 -c "
import json,sys,re
gv=sys.argv[1]
try: rel=[r for r in json.load(sys.stdin) if not r['draft']]
except Exception: rel=[]
def ok(r):
    names=[a['name'] for a in r['assets']]
    has=any(re.match(r'android-template-v'+re.escape(gv)+r'(\\.\\d+)?\\.zip$',n) for n in names)
    return has and any(re.match(r'(?i)poing.*admob.*\\.zip$',n) for n in names)
for pre in (False,True):
    for r in rel:
        if r['prerelease']==pre and ok(r):
            for a in r['assets']:
                if re.match(r'(?i)poing.*admob.*\\.zip$',a['name']):
                    print(a['browser_download_url']); sys.exit()
" "$gv"
}

fetch_zip() { # $1=ad $2=url_degiskeni $3=depolar $4=regex -> $WORK/$1.zip
  local url="${!2:-}"
  if [ -z "$url" ] && [ "$1" = admob ]; then
    url=$(pick_admob_url || true)
    [ -n "$url" ] && echo "  [admob] Godot ${GODOT_VERSION:-?} için uygun sürüm: $url"
  fi
  if [ -z "$url" ]; then
    for repo in $3; do
      echo "  [$1] $repo sürümleri aranıyor"
      url=""
      for mode in stable all; do
      local all; all=$(list_assets "$repo" $mode)
      echo "    ($mode)"; echo "$all" | sed 's/^/      /' | head -8
      url=$(echo "$all" | python3 -c "
import re,sys
rx=re.compile(sys.argv[1])
urls=[u.strip() for u in sys.stdin if u.strip().startswith('http') and u.strip().endswith('.zip')]
urls=[u for u in urls if not re.search(r'(?i)ios|iphone|source',u.rsplit('/',1)[-1])]
m=[u for u in urls if rx.search(u.rsplit('/',1)[-1])]
print(m[0] if m else '')" "$4" || true)
      [ -n "$url" ] && break
      done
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
  if [ -n "${PLUGINS_ONLY:-}" ] && ! echo ",$PLUGINS_ONLY," | grep -q ",$name,"; then echo "[$name] PLUGINS_ONLY nedeniyle atlandı"; continue; fi
  if [ -d "$dir" ]; then echo "[$name] $dir zaten var, atlandı"; continue; fi
  echo "[$name] kuruluyor"
  if ! fetch_zip "$name" "$var" "$repos" "$rx"; then
    echo "::error::[$name] eklenti paketi bulunamadı. ${var} değişkenine doğrudan .zip adresi ver (GitHub Variables) ya da eklentiyi Godot editöründen (AssetLib) kurup addons/ klasörünü repoya ekle."
    FAIL=1; continue
  fi
  rm -rf "$WORK/$name" && mkdir -p "$WORK/$name" && unzip -q "$WORK/$name.zip" -d "$WORK/$name"
  mkdir -p addons
  SRC=$(find "$WORK/$name" -maxdepth 3 -type d -name addons | head -1)
  if [ -n "$SRC" ]; then
    cp -r "$SRC"/. addons/
    # zip'te addons'un yanında assets/ (ör. bildirim simgeleri) varsa onu da projeye al
    if [ -d "$(dirname "$SRC")/assets" ]; then mkdir -p assets && cp -r "$(dirname "$SRC")/assets"/. assets/ && echo "[$name] assets/ kopyalandı"; fi
  else
    # zip kökünde doğrudan eklenti klasörleri var (içinde plugin.cfg): addons/ altına kopyala
    FOUND=0
    while IFS= read -r cfg; do
      d=$(dirname "$cfg"); cp -r "$d" "addons/$(basename "$d")"; FOUND=1
    done < <(find "$WORK/$name" -maxdepth 4 -name plugin.cfg)
    if [ "$FOUND" = 0 ]; then
      echo "::error::[$name] zip içinde eklenti (plugin.cfg) bulunamadı"; ls -R "$WORK/$name" | head -30; FAIL=1; continue
    fi
  fi
  echo "[$name] kuruldu: $(ls addons | tr '\n' ' ')"
done
[ "$FAIL" = 0 ] || exit 1

# AdMob Android ikili dosyaları (.aar) eksikse Poing'in android deposundan getir
if [ -d addons/admob ] && ! find addons/admob -name '*.aar' | grep -q .; then
  echo "[admob] .aar bulunamadı, godot-admob-android sürümlerinden aranıyor"
  ALL=$(list_assets poingstudios/godot-admob-android)
  echo "$ALL" | sed 's/^/      /' | head -12
  U=$(echo "$ALL" | grep -iE '\.(zip|aar)$' | grep -viE 'ios' | head -1 || true)
  if [ -n "$U" ]; then
    mkdir -p addons/admob/android/bin
    curl -fsSL -o "$WORK/adroid.bin" "$U"
    case "$U" in
      *.zip) unzip -qo "$WORK/adroid.bin" -d "$WORK/adroid" && find "$WORK/adroid" -name '*.aar' -exec cp {} addons/admob/android/bin/ \; ;;
      *.aar) cp "$WORK/adroid.bin" "addons/admob/android/bin/$(basename "$U")" ;;
    esac
  else
    echo "::warning::AdMob .aar dosyaları bulunamadı. Eklentiyi Godot editöründe etkinleştirip (otomatik indirir) addons/ klasörünü repoya ekleyin."
  fi
fi
echo "AdMob dosyaları:"; find addons/admob -maxdepth 4 \( -name '*.aar' -o -name plugin.cfg -o -name export_plugin.gd \) 2>/dev/null | head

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
