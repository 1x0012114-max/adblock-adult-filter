#!/system/bin/sh
# Forces ALL DNS through AdGuard Family, even if the user turns Private DNS off
MODDIR=${0%/*}; [ "$MODDIR" = "$0" ] && MODDIR=.
. $MODDIR/config
FAM4="94.140.14.15 94.140.15.16"
FAM6="2a10:50c0::bad1:ff 2a10:50c0::bad2:ff"
# public encrypted-DNS servers browsers use to bypass filtering
DOH="8.8.8.8 8.8.4.4 1.1.1.1 1.0.0.1 1.1.1.2 1.0.0.2 9.9.9.9 149.112.112.112 9.9.9.11 208.67.222.222 208.67.220.220 94.140.14.14 94.140.15.15 94.140.14.140 185.228.168.9 185.228.169.9 76.76.2.0 76.76.10.0 45.90.28.0 45.90.30.0 223.5.5.5 223.6.6.6 194.242.2.2 185.222.222.222"

off() {
  iptables -t nat -D OUTPUT -j ADB_DNS 2>/dev/null
  iptables -t nat -F ADB_DNS 2>/dev/null; iptables -t nat -X ADB_DNS 2>/dev/null
  iptables -D OUTPUT -j ADB_FW 2>/dev/null
  iptables -F ADB_FW 2>/dev/null; iptables -X ADB_FW 2>/dev/null
  ip6tables -D OUTPUT -j ADB_FW6 2>/dev/null
  ip6tables -F ADB_FW6 2>/dev/null; ip6tables -X ADB_FW6 2>/dev/null
}
off
[ "$FAMILYDNS" = "1" ] || exit 0

# 1) every normal DNS request (port 53) -> AdGuard Family
iptables -t nat -N ADB_DNS
for p in udp tcp; do
  iptables -t nat -A ADB_DNS -p $p --dport 53 -j DNAT --to-destination 94.140.14.15:53
done
iptables -t nat -I OUTPUT -j ADB_DNS

# 2) block other encrypted DNS (DoT 853 + known DoH servers), allow only Family
iptables -N ADB_FW
for ip in $FAM4; do iptables -A ADB_FW -d $ip -j RETURN; done
for p in tcp udp; do iptables -A ADB_FW -p $p --dport 853 -j REJECT; done
for ip in $DOH; do
  for p in tcp udp; do iptables -A ADB_FW -d $ip -p $p --dport 443 -j REJECT; done
done
iptables -I OUTPUT -j ADB_FW

# 3) IPv6: only Family DNS allowed
ip6tables -N ADB_FW6
for ip in $FAM6; do ip6tables -A ADB_FW6 -d $ip -j RETURN; done
for p in tcp udp; do
  ip6tables -A ADB_FW6 -p $p --dport 53 -j REJECT
  ip6tables -A ADB_FW6 -p $p --dport 853 -j REJECT
done
ip6tables -I OUTPUT -j ADB_FW6
echo "Firewall: all DNS forced through Family filter"
