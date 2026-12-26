#!/usr/bin/env bash
# Posts files (one path per line on stdin) to Discord: img/* -> photos, video/* -> videos.
# Skips subfolders of img/ (mail, itch, social covers), the logo and video cover images.
set -uo pipefail
fail=0
while IFS= read -r f; do
  [ -f "$f" ] || continue
  case "$f" in
    img/*/*|video/*/*|img/logo*|img/*video*) continue ;;
    img/*.jpg|img/*.jpeg|img/*.png|img/*.webp) hook="${DISCORD_PHOTOS:-}" ;;
    video/*.mp4|video/*.webm) hook="${DISCORD_VIDEOS:-}" ;;
    *) continue ;;
  esac
  if [ -z "$hook" ]; then echo "::warning::No webhook secret for $f, skipped"; continue; fi
  if [ "$(stat -c %s "$f")" -gt 10000000 ]; then echo "::warning::$f is over Discord's 10 MB limit, skipped"; continue; fi
  if curl -sS --fail --retry 3 -o /dev/null \
      --form-string 'payload_json={"allowed_mentions":{"parse":[]}}' \
      -F "files[0]=@\"$f\"" "$hook"; then
    echo "sent $f"
  else
    echo "::error::could not send $f"; fail=1
  fi
  sleep 1
done
exit $fail
