#!/system/bin/sh
MODDIR=${0%/*}
until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 5; done
sh $MODDIR/apply.sh > $MODDIR/apply.log 2>&1

# watchdog: puts protection back if someone turns it off
(
  i=0
  while true; do
    . $MODDIR/config
    if [ -n "$PINHASH" ]; then
      rm -f $MODDIR/disable $MODDIR/remove   # undo "disable"/"remove" in Magisk
    fi
    if [ "$FAMILYDNS" = "1" ]; then
      if [ "$(settings get global private_dns_mode)" != "hostname" ] || \
         [ "$(settings get global private_dns_specifier)" != "family.adguard-dns.com" ]; then
        settings put global private_dns_mode hostname
        settings put global private_dns_specifier family.adguard-dns.com
      fi
      iptables -t nat -C OUTPUT -j ADB_DNS 2>/dev/null || sh $MODDIR/firewall.sh >/dev/null 2>&1
    fi
    # weekly list update
    i=$((i + 1))
    if [ $i -ge 240 ]; then
      i=0
      last=$(cat $MODDIR/last_update 2>/dev/null || echo 0)
      [ $(( $(date +%s) - last )) -gt 604800 ] && sh $MODDIR/update.sh > $MODDIR/update.log 2>&1
    fi
    sleep 15
  done
) &
