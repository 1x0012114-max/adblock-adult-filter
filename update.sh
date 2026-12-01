#!/system/bin/sh
# Downloads the latest lists, then rebuilds hosts
MODDIR=${0%/*}; [ "$MODDIR" = "$0" ] && MODDIR=.
BASE=https://raw.githubusercontent.com/StevenBlack/hosts/master
BB=/data/adb/magisk/busybox
[ -x "$BB" ] || BB=/data/adb/ksu/bin/busybox
[ -x "$BB" ] || BB=/data/adb/ap/bin/busybox

fetch() {
  if command -v curl >/dev/null 2>&1; then curl -sSL --max-time 120 -o "$2" "$1"
  else $BB wget -q -T 120 -O "$2" "$1"; fi
}
getlist() { # url name
  fetch "$1" $MODDIR/dl.tmp
  grep -E '^0\.0\.0\.0[[:space:]]+[A-Za-z0-9._-]+' $MODDIR/dl.tmp \
    | awk '{print tolower($2)}' | grep -v '^0\.0\.0\.0$' > $MODDIR/dl.list
  n=$(wc -l < $MODDIR/dl.list)
  if [ "$n" -gt 10000 ]; then
    cat $MODDIR/dl.list > $MODDIR/lists/$2.txt; echo "$2: $n domains"
  else
    echo "$2: download failed, keeping old list"
  fi
  rm -f $MODDIR/dl.tmp $MODDIR/dl.list
}

echo "Downloading latest lists..."
getlist $BASE/hosts ads
getlist $BASE/alternates/porn-only/hosts adult
date +%s > $MODDIR/last_update
sh $MODDIR/apply.sh
