#!/system/bin/sh
# runs when the module is removed: give normal DNS back
if [ "$(settings get global private_dns_specifier)" = "family.adguard-dns.com" ]; then
  settings put global private_dns_mode opportunistic
fi
