# Command-line colours: gruvbox or ayu-dark (files in ../colours).
set -g shell_theme ayu-dark
test -f ~/.config/fish/colours/$shell_theme.fish; and source ~/.config/fish/colours/$shell_theme.fish
