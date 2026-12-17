#!/usr/bin/env bash
# Brings in the latest version of the labs. The codespace runs this every time it starts (see devcontainer.json).
# To pick up a change straight away, run it yourself:
#   bash .devcontainer/update-labs.sh
#
# The rule:
#   - Lab instructions (every .md file) always come from the course, so they're never out of date.
#   - Any other file you've changed or created is yours: it's never overwritten or deleted.
#   - Anything else that's new or changed in the course just arrives.
# It never commits, pushes or deletes your work, and it needs no GitHub permissions.

cd "$(dirname "$0")/.." || exit 0
git rev-parse --git-dir >/dev/null 2>&1 || exit 0

branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
gitdir=$(git rev-parse --git-dir)
if [ -z "$branch" ] || [ "$branch" = HEAD ] || [ -e "$gitdir/MERGE_HEAD" ] || [ -d "$gitdir/rebase-merge" ] || [ -d "$gitdir/rebase-apply" ]; then
  exit 0   # something unusual is going on in git: leave everything as it is
fi

if ! git fetch --quiet origin "$branch" 2>/dev/null; then
  echo "Couldn't reach GitHub, so you're keeping the version of the labs you already have."
  exit 0
fi
up=$(git rev-parse FETCH_HEAD)

# base: the version of the course this codespace last had. Without one, compare against an empty folder.
base=$(git merge-base HEAD "$up" 2>/dev/null) || base=$(git hash-object -t tree /dev/null)
if [ "$base" = "$up" ]; then
  echo "The labs are up to date."
  exit 0
fi

blob() { git rev-parse --quiet --verify "$1:$2" 2>/dev/null; }

take_course_version() {
  if blob "$up" "$1" >/dev/null; then
    git checkout --quiet "$up" -- "$1"
  else
    rm -f -- "$1"
  fi
}

updated=0
kept=0
while IFS= read -r -d '' f; do
  if [[ "$f" == *.md ]]; then
    take_course_version "$f"; updated=$((updated + 1)); continue
  fi
  old=$(blob "$base" "$f")
  if [ -e "$f" ] || [ -L "$f" ]; then
    mine=$(git hash-object -- "$f")
  else
    mine=""
  fi
  if [ "$mine" = "$old" ]; then
    take_course_version "$f"; updated=$((updated + 1))   # untouched by the student: take the course's version
  else
    kept=$((kept + 1))                                  # changed, created or deleted by the student: theirs wins
  fi
done < <(git diff --name-only -z --no-renames "$base" "$up")

# Point the codespace at the latest course version. This changes no files: work you've done shows as your changes.
git reset --quiet "$up"

echo "Labs updated: $updated file(s) brought up to date."
if [ "$kept" -gt 0 ]; then
  echo "$kept file(s) you've changed were left as they are."
fi
exit 0
