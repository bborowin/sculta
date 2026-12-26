#!/bin/sh
# Merge new commits from the original Sculta repository into main of the fork on GitHub.
# Needs the GitHub CLI, logged in. A conflict ends with an error and changes nothing.
set -e
gh api -X POST repos/bborowin/sculta/merge-upstream -f branch=main --jq .message
