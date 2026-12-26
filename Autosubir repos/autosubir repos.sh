#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"

REPOS_FILE="${1:-$SCRIPT_DIR/repos.txt}"
COMMIT_MSG="${2:-chore: sync changes}"

while IFS= read -r repo || [[ -n "$repo" ]]; do
  # Ignorar líneas vacías o comentarios
  [[ -z "$repo" || "$repo" =~ ^[[:space:]]*# ]] && continue

  # Permitir rutas absolutas o relativas a BASE_DIR
  if [[ "$repo" = /* ]]; then
    repo_path="$repo"
  else
    repo_path="$BASE_DIR/$repo"
  fi

  if [[ ! -d "$repo_path/.git" ]]; then
    echo "Saltando '$repo': no es un repositorio Git válido."
    continue
  fi

  echo "=== Procesando $repo ==="
  git -C "$repo_path" add -A

  if git -C "$repo_path" diff --cached --quiet; then
    echo "Sin cambios para commitear."
    continue
  fi

  git -C "$repo_path" commit -m "$COMMIT_MSG"
  git -C "$repo_path" push
done < "$REPOS_FILE"
