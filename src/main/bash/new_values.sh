#!/usr/local/bin/bash

unset MACSEC_ACCOUNT
unset MACSEC_KEYS
unset MACSEC_SERVICE

while [[ $# -gt 0 ]]; do
 if [[ $# -lt 2 ]]; then echo 'Wrong flags!' >&2; exit 1; fi
 case "$1" in
  '--account')
   if [[ -v MACSEC_ACCOUNT ]]; then echo "\"$1\" already used!" >&2; exit 1; fi
   MACSEC_ACCOUNT="$2"; shift 2;;
  '--keys')
   if [[ -v MACSEC_KEYS ]]; then echo "\"$1\" already used!" >&2; exit 1; fi
   MACSEC_KEYS="$2"; shift 2;;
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

if [[ ! -v MACSEC_KEYS ]]; then
 MACSEC_KEYS="${HOME}/.private/${MACSEC_SERVICE}.gpg"; fi

if [[ -z "${MACSEC_KEYS}" ]]; then
 echo 'No keys!' >&2; exit 1
elif [[ -L "${MACSEC_KEYS}" ]]; then
 echo "\"${MACSEC_KEYS}\" is a symlink!" >&2; exit 1
fi
MACSEC_KEYS="$(realpath -- "${MACSEC_KEYS}")"
if [[ $? != 0 ]]; then
 echo 'Realpath keys error!' >&2; exit 1
elif [[ -e "${MACSEC_KEYS}" ]]; then
 echo "\"${MACSEC_KEYS}\" exists!" >&2; exit 1
fi

#

unset MACSEC_CODE
unset MACSEC_DST
unset MACSEC_PASSWORD
unset MACSEC_TMP

#

MACSEC_PASSWORD="$(/usr/bin/security find-generic-password -a "${MACSEC_ACCOUNT}" -s "${MACSEC_SERVICE}" -w 2> /dev/null)"

if [[ $? != 0 ]]; then
 echo 'Get password error!' >&2; exit 1; fi

#

MACSEC_DST="$(mktemp "${MACSEC_KEYS%/*}/XXXXXXXX")" || exit 1
MACSEC_TMP=$(mktemp -d) \
 && printf '%s' '{}' | gpg --batch --yes --quiet --symmetric --homedir "${MACSEC_TMP}" \
 --cipher-algo 'AES256' \
 --s2k-digest-algo 'SHA512' \
 --pinentry-mode loopback --passphrase-fd 3 3<<<"${MACSEC_PASSWORD}" -o "${MACSEC_DST}" \
 && /bin/mv -f -- "${MACSEC_DST}" "${MACSEC_KEYS}" && [[ ! -e "${MACSEC_DST}" ]]; MACSEC_CODE=$?
rm -f "${MACSEC_DST}"
rm -rf "${MACSEC_TMP}"

if [[ "${MACSEC_CODE}" != 0 || ! -s "${MACSEC_KEYS}" ]]; then
 rm -f "${MACSEC_KEYS}"
 echo 'Create keys error!' >&2
 exit 1
fi

#
