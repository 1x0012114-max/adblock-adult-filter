#!/system/bin/sh
MODDIR=${0%/*}; [ "$MODDIR" = "$0" ] && MODDIR=.
. $MODDIR/config
if [ -n "$PINHASH" ]; then
  echo "🔒 Protection is LOCKED with a PIN."
  echo "Open the module WebUI and enter your PIN to change settings."
  echo "Blocked now: $(cat $MODDIR/count 2>/dev/null) domains"
  sh $MODDIR/apply.sh
  exit 0
fi

key() {
  while true; do
    ev=$(getevent -lqc 1 2>/dev/null)
    case "$ev" in
      *KEY_VOLUMEUP*DOWN*)   return 0 ;;
      *KEY_VOLUMEDOWN*DOWN*) return 1 ;;
    esac
  done
}
ask() {
  echo ""; echo "$2"; echo "   Vol+ = ON     Vol- = OFF"
  if key; then eval "$1=1"; echo "   -> ON"; else eval "$1=0"; echo "   -> OFF"; fi
  sleep 0.4
}
echo "===== AdBlock & Adult Filter ====="
echo "Blocked now: $(cat $MODDIR/count 2>/dev/null) domains"
ask ADS       "Block ads & trackers?"
ask ADULT     "Block adult sites?"
ask FAMILYDNS "Strict Family filter (can't be bypassed by changing DNS)?"
ask UPD       "Download latest lists now?"
printf 'ADS=%s\nADULT=%s\nFAMILYDNS=%s\nPINHASH=\n' $ADS $ADULT $FAMILYDNS > $MODDIR/config
if [ "$UPD" = "1" ]; then sh $MODDIR/update.sh; else sh $MODDIR/apply.sh; fi
echo ""; echo "Done. Set a PIN in the WebUI to lock these settings."
