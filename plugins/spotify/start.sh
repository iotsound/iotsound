#!/usr/bin/env bash

if [[ -n "$SOUND_DISABLE_SPOTIFY" ]]; then
  echo "Spotify is disabled, exiting..."
  exit 0
fi

# --- ENV VARS ---
# SOUND_DEVICE_NAME: Set the device broadcast name for Spotify
# SOUND_SPOTIFY_BITRATE: Set the playback bitrate
SOUND_DEVICE_NAME=${SOUND_DEVICE_NAME:-"balenaSound Spotify $(echo "$BALENA_DEVICE_UUID" | cut -c -4)"}
SOUND_SPOTIFY_BITRATE=${SOUND_SPOTIFY_BITRATE:-160}

# SOUND_SPOTIFY_DISABLE_NORMALISATION: Disable volume normalization
if [[ -z ${SOUND_SPOTIFY_DISABLE_NORMALISATION+x} ]]; then
  set -- "$@" \
    --enable-volume-normalisation
fi

# SOUND_SPOTIFY_USERNAME: Spotify username whose cached credentials should be used
# Spotify no longer supports password login (librespot >= 0.5), so the device
# authenticates via zeroconf (Spotify Connect) the first time a client connects.
# Those credentials are cached in /var/cache/raspotify (persistent volume) and
# reused on later starts when SOUND_SPOTIFY_USERNAME matches.
if [[ -n "$SOUND_SPOTIFY_USERNAME" ]]; then
  set -- "$@" \
    --username "$SOUND_SPOTIFY_USERNAME"
fi

# SOUND_SPOTIFY_PASSWORD: no longer supported, kept only to warn existing setups
if [[ -n "$SOUND_SPOTIFY_PASSWORD" ]]; then
  echo "WARNING: SOUND_SPOTIFY_PASSWORD is ignored. Spotify no longer supports password login;"
  echo "         connect once from a Spotify app on the same network (zeroconf) instead."
fi

# SOUND_SPOTIFY_ENABLE_CACHE: Enable Spotify audio cache
if [[ -z ${SOUND_SPOTIFY_ENABLE_CACHE+x} ]]; then
  set -- "$@" \
    --disable-audio-cache
fi

# Start librespot
# We use set/$@ because librespot for some reason does not like env vars and quote escapes
echo "Starting Spotify plugin..."
echo "Device name: $SOUND_DEVICE_NAME"
[[ -n "$SOUND_SPOTIFY_USERNAME" ]] && echo "Using cached credentials for Spotify user (if available)."
[[ -n ${SOUND_SPOTIFY_DISABLE_NORMALISATION+x} ]] && echo "Volume normalization disabled."
[[ -n ${SOUND_SPOTIFY_ENABLE_CACHE+x} ]] && echo "Spotify audio cache enabled."

set -- /usr/bin/librespot \
  --backend pulseaudio \
  --name "$SOUND_DEVICE_NAME" \
  --bitrate "$SOUND_SPOTIFY_BITRATE" \
  --cache /var/cache/raspotify \
  --volume-ctrl linear \
  "$@"

exec "$@"
