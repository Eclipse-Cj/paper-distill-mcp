#!/bin/bash
# .claude/hooks/on-stop.sh: run scripts/check.sh when Claude tries to stop.
# Exit 0 lets Claude stop; exit 2 sends it back with the failure on stderr.
# Runs in cloud sessions. Locally only when PD_STOP_CHECK=1 is set, because
# local hooks run outside the sandbox.
[ "$CLAUDE_CODE_REMOTE" = "true" ] || [ "$PD_STOP_CHECK" = "1" ] || exit 0
cd "$CLAUDE_PROJECT_DIR" || exit 2

# One counter per project, so parallel sessions in other repos don't share it
KEY=$(printf '%s' "$CLAUDE_PROJECT_DIR" | cksum | cut -d' ' -f1)
TRIES="/tmp/check.tries.$KEY"
LOG="/tmp/check.log.$KEY"

# Checks pass, so Claude can stop
if bash scripts/check.sh > "$LOG" 2>&1 < /dev/null; then
  rm -f "$TRIES"; exit 0
fi

# Still failing after three tries, so let Claude stop and say so
echo try >> "$TRIES"
if [ "$(wc -l < "$TRIES")" -gt 3 ]; then
  rm -f "$TRIES"
  echo '{"systemMessage": "scripts/check.sh is still failing after three tries"}'
  exit 0
fi

# Show Claude what failed and send it back
echo "scripts/check.sh failed:" >&2
tail -n 80 "$LOG" | tail -c 8000 >&2
echo "If a check is wrong or you can't reach something, don't work around it. Say what's blocking you." >&2
echo "Checks failed"
exit 2
