#!/bin/bash
set -e

# Standardwerte aus Umgebungsvariablen lesen
EMAIL="${KOMOOT_EMAIL}"
PASSWORD="${KOMOOT_PASSWORD}"
OUTPUT_DIR="${OUTPUT_DIR:-/app/gpx}"
SKIP_EXISTING="${KOMOOT_SKIP_EXISTING:-false}"
ADD_DATE="${KOMOOT_ADD_DATE:-false}"
TOUR_TYPE="${KOMOOT_TOUR_TYPE:-}"
SEPARATE_TOUR_TYPES="${KOMOOT_SEPARATE_TOUR_TYPES:-false}"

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

run_komootgpx() {
  local tour_type="$1"
  local target_dir="$2"
  local args=(-o "${target_dir}" -m "${EMAIL}" -p "${PASSWORD}" -a)
  local display_args=()

  if is_true "$SKIP_EXISTING"; then
    args+=(-s)
    display_args+=(-s)
  fi

  if is_true "$ADD_DATE"; then
    args+=(-D)
    display_args+=(-D)
  fi

  if [ -n "$tour_type" ]; then
    args+=(-t "$tour_type")
    display_args+=(-t "$tour_type")
  fi

  echo "Führe aus: komootgpx -o ${target_dir} -m <zensiert> -p <zensiert> -a ${display_args[*]}"
  komootgpx "${args[@]}"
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

if is_true "$SEPARATE_TOUR_TYPES"; then
  if [ -z "$TOUR_TYPE" ] || [ "$TOUR_TYPE" = "all" ]; then
    TOUR_TYPES=(planned recorded)
  else
    TOUR_TYPES=("$TOUR_TYPE")
  fi

  for tour_type in "${TOUR_TYPES[@]}"; do
    target_dir="${OUTPUT_DIR}/${tour_type}"
    mkdir -p "${target_dir}"
    run_komootgpx "$tour_type" "${target_dir}"
  done
else
  run_komootgpx "$TOUR_TYPE" "${OUTPUT_DIR}"
fi
