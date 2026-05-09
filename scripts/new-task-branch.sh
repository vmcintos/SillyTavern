#!/usr/bin/env bash
set -euo pipefail

fail() {
    echo "ERROR: $1" >&2
    exit 1
}

usage() {
    cat <<'EOF'
Usage:
  scripts/new-task-branch.sh <task-name> [--base <branch>] [--prefix <prefix>]

Examples:
  scripts/new-task-branch.sh docs-cleanup
  scripts/new-task-branch.sh fix-save-ui --base master --prefix feature

Behavior:
  - requires a clean working tree
  - fetches origin
  - fast-forwards the base branch from origin/<base>
  - creates and checks out <prefix>/<sanitized-task-name>
EOF
}

sanitize_branch_fragment() {
    local input="$1"
    printf '%s' "$input" \
        | tr '[:upper:]' '[:lower:]' \
        | sed -E 's/[^a-z0-9._-]+/-/g; s/^-+//; s/-+$//; s/-+/-/g'
}

TASK_NAME=""
BASE_BRANCH="master"
PREFIX="feature"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --base)
            shift
            [[ $# -gt 0 ]] || fail "--base requires a branch name."
            BASE_BRANCH="$1"
            ;;
        --prefix)
            shift
            [[ $# -gt 0 ]] || fail "--prefix requires a prefix."
            PREFIX="$1"
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        -*)
            fail "Unknown option: $1"
            ;;
        *)
            if [[ -n "$TASK_NAME" ]]; then
                fail "Only one task name is supported."
            fi
            TASK_NAME="$1"
            ;;
    esac
    shift
done

[[ -n "$TASK_NAME" ]] || {
    usage
    exit 1
}

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || fail "Run this inside a git repository."

if [[ -n "$(git status --short)" ]]; then
    fail "Working tree is not clean. Commit or stash changes before creating a task branch."
fi

if ! git remote get-url origin >/dev/null 2>&1; then
    fail "Remote 'origin' is not configured."
fi

TASK_SLUG="$(sanitize_branch_fragment "$TASK_NAME")"
[[ -n "$TASK_SLUG" ]] || fail "Task name did not produce a valid branch slug."

BRANCH_NAME="${PREFIX}/${TASK_SLUG}"

if git show-ref --verify --quiet "refs/heads/${BRANCH_NAME}"; then
    fail "Local branch '${BRANCH_NAME}' already exists."
fi

if git ls-remote --exit-code --heads origin "${BRANCH_NAME}" >/dev/null 2>&1; then
    fail "Remote branch '${BRANCH_NAME}' already exists on origin."
fi

echo "Fetching origin..."
git fetch origin

if ! git show-ref --verify --quiet "refs/remotes/origin/${BASE_BRANCH}"; then
    fail "Remote branch 'origin/${BASE_BRANCH}' does not exist."
fi

CURRENT_BRANCH="$(git branch --show-current)"
if [[ "$CURRENT_BRANCH" != "$BASE_BRANCH" ]]; then
    echo "Checking out ${BASE_BRANCH}..."
    git checkout "$BASE_BRANCH"
fi

echo "Fast-forwarding ${BASE_BRANCH} from origin/${BASE_BRANCH}..."
git pull --ff-only origin "$BASE_BRANCH"

echo "Creating ${BRANCH_NAME}..."
git checkout -b "$BRANCH_NAME"

cat <<EOF

Ready.

Base branch:   ${BASE_BRANCH}
Task branch:   ${BRANCH_NAME}

Next steps:
  1. Ask the AI to work on ${BRANCH_NAME}
  2. Push when ready: git push -u origin ${BRANCH_NAME}
  3. Open a PR into ${BASE_BRANCH}
EOF
