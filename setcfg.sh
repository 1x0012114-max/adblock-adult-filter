#!/system/bin/sh
# usage: setcfg.sh KEY 0|1 [PIN]
MODDIR=${0%/*}; [ "$MODDIR" = "$0" ] && MODDIR=.; . $MODDIR/lib.sh
case "$1" in ADS|ADULT|FAMILYDNS) ;; *) echo "bad key"; exit 1;; esac
case "$2" in 0|1) ;; *) echo "bad value"; exit 1;; esac
pinok "$3" || { echo "WRONG_PIN"; exit 2; }
setkey $1 $2
sh $MODDIR/apply.sh
