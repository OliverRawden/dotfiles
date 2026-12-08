#!/usr/bin/env bash
# Proton Drive incremental backup with progress indicator
# Resumable: re-running skips files whose content (SHA-1) already matches on Drive.
# Changed or incomplete files are uploaded; identical ones are skipped automatically.

set -euo pipefail

PROTON_DRIVE_BIN="${PROTON_DRIVE_BIN:-proton-drive}"
BACKUP_ROOT="/my-files/Backups"
BACKUP_PARENT="/my-files"
BACKUP_NAME="Backups"
LOG_DIR="${HOME}/.local/share/proton-drive-backup"
SKIP_THUMBNAILS=true
CONTINUE_ON_ERROR=true

FOLDERS=(
  "Documents"
  "Pictures"
  "Movies"
  "Developer"
  "Desktop"
  "Music"
  ".config"
  ".scripts"
)

mkdir -p "$LOG_DIR"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
LOG_FILE="${LOG_DIR}/backup-${TIMESTAMP}.log"

# Simple spinner characters
SPINNER=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')

log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

# Spinner that runs while a command is executing
run_with_spinner() {
  local desc="$1"
  shift
  local cmd=("$@")
  local i=0
  local pid

  # Start the command in the background, redirecting its output to the log
  "${cmd[@]}" >>"$LOG_FILE" 2>&1 &
  pid=$!

  # Show spinner while it runs
  while kill -0 "$pid" 2>/dev/null; do
    printf "\r  %s %s" "${SPINNER[i]}" "$desc"
    i=$(((i + 1) % ${#SPINNER[@]}))
    sleep 0.1
  done

  # Clear the spinner line and check result
  wait "$pid"
  local status=$?
  printf "\r"
  return $status
}

if ! command -v "$PROTON_DRIVE_BIN" >/dev/null 2>&1; then
  echo "Error: '${PROTON_DRIVE_BIN}' not found in PATH." >&2
  exit 1
fi

log "Starting Proton Drive backup"
echo "Proton Drive backup — $(date)"
echo "Log: $LOG_FILE"
echo

# Ensure remote backup root exists
if ! "$PROTON_DRIVE_BIN" filesystem list "$BACKUP_ROOT" >/dev/null 2>&1; then
  echo "Creating remote folder: $BACKUP_ROOT"
  if run_with_spinner "Creating Backups folder..." \
    "$PROTON_DRIVE_BIN" filesystem create-folder "$BACKUP_PARENT" "$BACKUP_NAME"; then
    log "Created $BACKUP_ROOT"
  else
    log "Failed to create $BACKUP_ROOT"
    echo "Failed to create remote folder. Check log."
    exit 1
  fi
else
  log "Remote folder already exists: $BACKUP_ROOT"
fi

total=${#FOLDERS[@]}
current=0
failed=0

for folder in "${FOLDERS[@]}"; do
  ((current++)) || true
  local_path="${HOME}/${folder}"

  if [[ ! -e "$local_path" ]]; then
    log "SKIP missing: $local_path"
    printf "\r[%d/%d] SKIP (missing): %s\n" "$current" "$total" "$folder"
    continue
  fi

  printf "\r[%d/%d] %s\n" "$current" "$total" "$folder"
  log "Backing up: $local_path → ${BACKUP_ROOT}/${folder}"

  cmd=(
    "$PROTON_DRIVE_BIN"
    filesystem upload
    "$local_path"
    "$BACKUP_ROOT"
    --folder-conflict-strategy merge
    --file-conflict-strategy create-new-revision
  )
  [[ "$SKIP_THUMBNAILS" == true ]] && cmd+=(--skip-thumbnails)

  if run_with_spinner "Uploading (skipping unchanged files)..." "${cmd[@]}" --json; then
    log "SUCCESS: $folder"
    printf "\r[%d/%d] Done: %s\n" "$current" "$total" "$folder"
  else
    log "FAILED: $folder"
    printf "\r[%d/%d] FAILED: %s (see log)\n" "$current" "$total" "$folder"
    ((failed++)) || true
    [[ "$CONTINUE_ON_ERROR" == true ]] || exit 1
  fi
done

echo
log "Finished. Failed folders: $failed"
if [[ $failed -eq 0 ]]; then
  echo "All folders completed successfully."
  exit 0
else
  echo "Completed with $failed failure(s). Re-run the script to continue — unchanged files will be skipped."
  exit 1
fi
