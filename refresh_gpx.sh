#!/bin/bash

# Standardwerte aus Umgebungsvariablen lesen
EMAIL="${KOMOOT_EMAIL}"
PASSWORD="${KOMOOT_PASSWORD}"
OUTPUT_DIR="${OUTPUT_DIR:-/app/gpx}"
SKIP_EXISTING="${KOMOOT_SKIP_EXISTING:-false}"
ADD_DATE="${KOMOOT_ADD_DATE:-false}"
TOUR_TYPE="${KOMOOT_TOUR_TYPE:-}"

is_true() {
  case "${1,,}" in
    1|true|yes|on)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

# Überprüfen, ob E-Mail und Passwort vorhanden sind
if [ -z "$EMAIL" ] || [ -z "$PASSWORD" ]; then
  echo "Fehler: KOMOOT_EMAIL und KOMOOT_PASSWORD Umgebungsvariablen müssen gesetzt sein."
  exit 1
fi

# Tour-Typ validieren, falls gesetzt
if [ -n "$TOUR_TYPE" ]; then
  case "${TOUR_TYPE,,}" in
    planned|recorded|all)
      TOUR_TYPE="${TOUR_TYPE,,}"
      ;;
    *)
      echo "Fehler: KOMOOT_TOUR_TYPE muss \"planned\", \"recorded\" oder \"all\" sein."
      exit 1
      ;;
  esac
fi

# Unsichere Ausgabeverzeichnisse ablehnen
case "${OUTPUT_DIR}" in
  ""|"/")
    echo "Fehler: OUTPUT_DIR darf nicht leer oder \"/\" sein."
    exit 1
    ;;
esac

# Ausgabeverzeichnis sicherstellen
mkdir -p "${OUTPUT_DIR}"

# Ausgabeverzeichnis leeren, außer bestehende Dateien sollen beibehalten werden
if is_true "$SKIP_EXISTING"; then
  echo "Behalte bestehende GPX-Dateien in: ${OUTPUT_DIR}"
else
  echo "Leere Ausgabeverzeichnis: ${OUTPUT_DIR}"
  rm -rf -- "${OUTPUT_DIR:?}"/*
fi

# KomootGPX-Befehl zusammenstellen
EXTRA_OPTS=()

if is_true "$SKIP_EXISTING"; then
  EXTRA_OPTS+=(-s)
fi

if is_true "$ADD_DATE"; then
  EXTRA_OPTS+=(-D)
fi

if [ -n "$TOUR_TYPE" ]; then
  EXTRA_OPTS+=(-t "$TOUR_TYPE")
fi

echo "Führe aus: komootgpx -o ${OUTPUT_DIR} -m <zensiert> -p <zensiert> -a ${EXTRA_OPTS[*]}"
komootgpx -o "${OUTPUT_DIR}" -m "${EMAIL}" -p "${PASSWORD}" -a "${EXTRA_OPTS[@]}"
