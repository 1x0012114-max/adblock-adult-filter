#!/system/bin/sh
# usage: setpin.sh OLDPIN NEWPIN   (NEWPIN empty = remove lock)
MODDIR=${0%/*}; [ "$MODDIR" = "$0" ] && MODDIR=.; . $MODDIR/lib.sh
pinok "$1" || { echo "WRONG_PIN"; exit 2; }
case "$2" in
  "") setkey PINHASH ""; echo "UNLOCKED" ;;
  *[!0-9]*) echo "BAD_PIN"; exit 1 ;;
  *) [ ${#2} -ge 4 ] || { echo "BAD_PIN"; exit 1; }
     setkey PINHASH "$(printf %s "$2" | sha256sum | cut -d' ' -f1)"; echo "LOCKED" ;;
esac
sh $MODDIR/apply.sh >/dev/null
