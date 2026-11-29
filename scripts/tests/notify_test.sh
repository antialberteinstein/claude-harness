#!/usr/bin/env bash
# Kiểm tra notify.sh chọn đúng cách báo. Chạy: bash ~/.claude/scripts/tests/notify_test.sh
script="$(dirname "$0")/../notify.sh"
in='{"hook_event_name":"Stop","cwd":"/x/demo"}'
fail=0
check() {  # tên, kỳ vọng (seq|os), env...
  local name=$1 want=$2; shift 2
  out=$(env -i PATH="$PATH" HOME="$HOME" "$@" CLAUDE_NOTIFY_SOUND=0 bash "$script" <<<"$in")
  [[ "$out" == *terminalSequence* ]] && got=seq || got=os
  if [[ "$got" == "$want" ]]; then echo "ok   $name"; else echo "FAIL $name (want $want, got $got)"; fail=1; fi
}
check "iTerm2 trực tiếp → OSC 9"            seq TERM_PROGRAM=iTerm.app
check "Ghostty trực tiếp → OSC 777"         seq TERM_PROGRAM=ghostty
check "Kitty trực tiếp → OSC 99"            seq KITTY_WINDOW_ID=1
check "iTerm2 + terminal nvim → OSC 9 (nvim chuyển tiếp)" seq TERM_PROGRAM=iTerm.app NVIM=/tmp/nvim.sock
check "Kitty + terminal nvim → OSC 99 (nvim chuyển tiếp)" seq KITTY_WINDOW_ID=1 NVIM=/tmp/nvim.sock
check "iTerm2 + tmux → hệ điều hành"        os  TERM_PROGRAM=iTerm.app TMUX=1
exit $fail
