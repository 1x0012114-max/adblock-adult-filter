# Changelog

## v3.0
- Strict mode: forces all DNS through a family filter; filter keeps working even
  if the device's DNS is changed or turned off, and browsers can't bypass it.
- PIN lock: once set, settings can't be changed and the module can't be disabled
  or removed from the manager without the PIN.
- Arabic Web UI: toggles, domain tester, custom block/allow lists, update button.
- Blocks ~80k ad/tracker domains + ~77k adult-site domains (StevenBlack lists).
- Weekly auto-update of the lists.
