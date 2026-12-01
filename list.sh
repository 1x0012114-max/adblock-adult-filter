#!/system/bin/sh
# usage: list.sh add|del block|allow DOMAIN [PIN]
MODDIR=${0%/*}; [ "$MODDIR" = "$0" ] && MODDIR=.; . $MODDIR/lib.sh
case "$2" in block|allow) ;; *) exit 1;; esac
echo "$3" | grep -Eq '^[a-z0-9.-]+\.[a-z]{2,}$' || { echo "BAD_DOMAIN"; exit 1; }
# protected: adding exceptions, or removing your own blocks
if [ "$2" = "allow" ] && [ "$1" = "add" ] || [ "$2" = "block" ] && [ "$1" = "del" ]; then
  pinok "$4" || { echo "WRONG_PIN"; exit 2; }
fi
F=$MODDIR/custom/$2.txt
case "$1" in
  add) for d in "$3" "www.$3"; do grep -qxF "$d" $F || echo "$d" >> $F; done ;;
  del) grep -vxF -e "$3" -e "www.$3" $F > $F.t; cat $F.t > $F; rm -f $F.t ;;
esac
sh $MODDIR/apply.sh
