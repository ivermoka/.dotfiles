if command -v tmux >/dev/null && [ -z "$TMUX" ]; then
  for s in home work; do
    tmux has-session -t "=$s" 2>/dev/null || tmux new-session -d -s "$s"
  done
  tmux attach -t home
fi
