# shared helpers (sourced)
. $MODDIR/config
pinok() { # $1 = pin
  [ -z "$PINHASH" ] && return 0
  case "$1" in *[!0-9]*|"") return 1;; esac
  [ "$(printf %s "$1" | sha256sum | cut -d' ' -f1)" = "$PINHASH" ]
}
setkey() { # key value
  if grep -q "^$1=" $MODDIR/config; then sed -i "s/^$1=.*/$1=$2/" $MODDIR/config
  else echo "$1=$2" >> $MODDIR/config; fi
}
