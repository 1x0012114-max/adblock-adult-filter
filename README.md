# AdBlock & Adult Filter

A systemless Magisk/KernelSU/APatch module that blocks ads, trackers, and adult
websites across the whole device. Built for Android phones with root.

**⬇️ Download:** [AdBlock-Filter.zip](https://github.com/1x0012114-max/adblock-adult-filter/raw/main/AdBlock-Filter.zip)

## Features

- Blocks ~80,000 ad & tracker domains and ~77,000 adult-site domains (StevenBlack lists)
- **Strict mode**: forces all DNS through a family filter, so the filter still
  works even if someone changes or disables the device's DNS
- **PIN lock**: once a PIN is set, settings can't be changed and the module can't
  be disabled or removed from the manager app without it
- Arabic Web UI (works in KernelSU / APatch, or via WebUI X / MMRL on Magisk)
- Test any domain, add your own blocked sites, or add exceptions
- Lists auto-update weekly; manual update button included
- Fully systemless — removing the module and rebooting restores everything

## Install

1. Download [AdBlock-Filter.zip](https://github.com/1x0012114-max/adblock-adult-filter/raw/main/AdBlock-Filter.zip).
2. In Magisk / KernelSU / APatch: **Modules → Install from storage** → pick the zip.
3. Reboot.
4. Turn **off** "Systemless hosts" in Magisk settings if it is on.

## Open the Web UI

- **KernelSU / APatch**: tap the module's WebUI entry.
- **Magisk**: install the **WebUI X** or **MMRL** app and open it from there.
- **No extra app**: use the **Action** button next to the module (volume-key menu).

## How strict mode works

Normal DNS requests (port 53) are redirected to AdGuard Family DNS, and other
encrypted-DNS servers (DoT port 853 and known public DoH IPs) are blocked, so a
browser can't quietly bypass the filter with its own DNS.

## Credits

- Block lists: [StevenBlack/hosts](https://github.com/StevenBlack/hosts) (MIT)
- Family DNS: [AdGuard DNS](https://adguard-dns.io/)

## License

MIT — see `LICENSE`.

## Disclaimer

Provided as-is. It modifies system behavior on a rooted device; use at your own
risk. The authors are not responsible for any damage or data loss.
