#!/bin/bash

source "$(dirname "${BASH_SOURCE[0]}")/healthchecks.sh"

echo "Starting quick sync of $GMVAULT_EMAIL_ADDRESS."

gmvault sync -t quick -d /data $GMVAULT_OPTIONS $GMVAULT_EMAIL_ADDRESS 2>&1 | tee /data/${GMVAULT_EMAIL_ADDRESS}_quick.log

if [[ -n "${GMVAULT_SEND_REPORTS_TO}" ]]; then
  echo "Report is sent to $GMVAULT_SEND_REPORTS_TO."
  cat /data/${GMVAULT_EMAIL_ADDRESS}_quick.log | mail -s "Mail Backup (quick) | $GMVAULT_EMAIL_ADDRESS | `date +'%Y-%m-%d %r %Z'`" $GMVAULT_SEND_REPORTS_TO
fi

if [[ -n "$healthchecks_url" ]]; then
  healthchecks_ping "" --data-raw "$(tail -c 100000 /data/${GMVAULT_EMAIL_ADDRESS}_quick.log)"
fi

echo "Quick sync complete."
