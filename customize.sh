ui_print "- AdBlock & Adult Filter v3"
ui_print "- Ads/trackers + adult sites (~157k domains)"
OLD=/data/adb/modules/adblock_hosts
if [ -f $OLD/config ]; then
  cp $OLD/config $MODPATH/config
  cp $OLD/custom/*.txt $MODPATH/custom/ 2>/dev/null
  sed -i 's/^FAMILYDNS=.*/FAMILYDNS=1/' $MODPATH/config
  grep -q '^PINHASH=' $MODPATH/config || echo 'PINHASH=' >> $MODPATH/config
  ui_print "- Kept your previous settings (Strict filter ON)"
fi
[ -d /data/adb/modules/hosts ] && ui_print "! Turn OFF 'Systemless hosts' in Magisk settings"
set_perm_recursive $MODPATH 0 0 0755 0644
for f in apply.sh update.sh setcfg.sh setpin.sh list.sh firewall.sh service.sh action.sh; do set_perm $MODPATH/$f 0 0 0755; done
# build the initial hosts file now
sh $MODPATH/apply.sh >/dev/null 2>&1
sed -i "s/^description=.*/description=Reboot to activate/" $MODPATH/module.prop
ui_print "- Done. Reboot to activate."
