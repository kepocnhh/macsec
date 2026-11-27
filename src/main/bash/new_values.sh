#!/usr/local/bin/bash

unset MACSEC_ACCOUNT
unset MACSEC_SERVICE

while [[ $# -gt 0 ]]; do
 if [[ $# -lt 2 ]]; then echo 'Wrong flags!' >&2; exit 1; fi
 case "$1" in
  '--account')
   if [[ -v MACSEC_ACCOUNT ]]; then echo "\"$1\" already used!" >&2; exit 1; fi
   MACSEC_ACCOUNT="$2"; shift 2;;
  '--service')
   if [[ -v MACSEC_SERVICE ]]; then echo "\"$1\" already used!" >&2; exit 1; fi
   MACSEC_SERVICE="$2"; shift 2;;
  *) echo "\"$1\" is not supported!" >&2; exit 1;;
 esac
done

#

if [[ ! -v MACSEC_ACCOUNT ]]; then
 MACSEC_ACCOUNT="${USER}"; fi

if [[ -z "${MACSEC_ACCOUNT}" ]]; then
 echo 'No account!' >&2; exit 1; fi

#

if [[ ! -v MACSEC_SERVICE ]]; then
 MACSEC_SERVICE='macsec'; fi

if [[ -z "${MACSEC_SERVICE}" ]]; then
 echo 'No service!' >&2; exit 1; fi

#

MACSEC_PASSWORD="$(/usr/bin/security find-generic-password -a "${MACSEC_ACCOUNT}" -s "${MACSEC_SERVICE}" -w 2> /dev/null)"

if [[ $? != 0 ]]; then
 echo 'Get password error!' >&2; exit 1; fi

#

echo 'Not implemented!' >&2; exit 1 # todo
