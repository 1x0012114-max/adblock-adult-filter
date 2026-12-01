#!/system/bin/sh
# Builds the hosts file from config + lists + custom entries
MODDIR=${0%/*}; [ "$MODDIR" = "$0" ] && MODDIR=.
. $MODDIR/config
HOSTS=$MODDIR/system/etc/hosts
TMP=$MODDIR/hosts.build
ALLOW=$MODDIR/custom/allow.txt

{
  echo "127.0.0.1 localhost"
  echo "::1 ip6-localhost"
  [ "$ADS" = "1" ]   && cat $MODDIR/lists/ads.txt
  [ "$ADULT" = "1" ] && cat $MODDIR/lists/adult.txt
  # stop browsers from bypassing the filter with their own encrypted DNS
  [ "$FAMILYDNS" = "1" ] && cat $MODDIR/lists/doh.txt
  cat $MODDIR/custom/block.txt 2>/dev/null
} | grep -E '^[a-z0-9._-]+$|^(127|::1)' | {
  if [ -s "$ALLOW" ]; then grep -vxFf "$ALLOW"; else cat; fi
} | awk '!seen[$0]++' | sed -E 's/^([a-z0-9._-]+)$/0.0.0.0 \1/' > $TMP

# write in place so the active mount sees the change immediately
cat $TMP > $HOSTS
N=$(grep -c '^0\.0\.0\.0 ' $TMP)
rm -f $TMP

# Family DNS (extra layer: blocks adult sites + forces SafeSearch)
if [ "$FAMILYDNS" = "1" ]; then
  settings put global private_dns_mode hostname
  settings put global private_dns_specifier family.adguard-dns.com
elif [ "$(settings get global private_dns_specifier)" = "family.adguard-dns.com" ]; then
  settings put global private_dns_mode opportunistic
fi

sh $MODDIR/firewall.sh >/dev/null 2>&1

on() { [ "$1" = "1" ] && echo ON || echo OFF; }
L=""; [ -n "$PINHASH" ] && L="[Locked] "
DESC="${L}Ads: $(on $ADS) - Adult: $(on $ADULT) - Family DNS: $(on $FAMILYDNS) - $N domains blocked"
grep -v '^description=' $MODDIR/module.prop > $MODDIR/mp.t
echo "description=$DESC" >> $MODDIR/mp.t
cat $MODDIR/mp.t > $MODDIR/module.prop; rm -f $MODDIR/mp.t
echo "$N" > $MODDIR/count
echo "Applied: $N domains blocked"
