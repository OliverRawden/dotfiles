# Gruvbox Dark Hard command colours. Same map as ../fish/conf.d/gruvbox-dark-hard.fish.
# This file must be sourced last so the highlighter wraps the line editor.

# Grey suggestions, matching fish_color_autosuggestion.
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#928374'

# Selection matches fish_color_selection.
zle_highlight=(
  region:'bg=#504945'
  special:standout
  suffix:bold
  isearch:underline
)

typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[default]='fg=#EBDBB2'
ZSH_HIGHLIGHT_STYLES[command]='fg=#83A598'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#83A598'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#83A598'
ZSH_HIGHLIGHT_STYLES[function]='fg=#83A598'
ZSH_HIGHLIGHT_STYLES[hashed-command]='fg=#83A598'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#FE8019'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#FE8019'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#FE8019'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#B8BB26'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#B8BB26'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=#B8BB26'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument]='fg=#B8BB26'
ZSH_HIGHLIGHT_STYLES[redirection]='fg=#D3869B'
ZSH_HIGHLIGHT_STYLES[assign]='fg=#8EC07C'
ZSH_HIGHLIGHT_STYLES[path]='fg=#8EC07C,underline'
ZSH_HIGHLIGHT_STYLES[path_prefix]='fg=#8EC07C,underline'
ZSH_HIGHLIGHT_STYLES[autodirectory]='fg=#8EC07C,underline'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=#8EC07C'
ZSH_HIGHLIGHT_STYLES[history-expansion]='fg=#8EC07C'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#FABD2F'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#FABD2F'
ZSH_HIGHLIGHT_STYLES[comment]='fg=#928374'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#FB4934'
ZSH_HIGHLIGHT_STYLES[arg0]='fg=#83A598'
ZSH_HIGHLIGHT_STYLES[bracket-level-1]='fg=#FE8019'
ZSH_HIGHLIGHT_STYLES[bracket-level-2]='fg=#8EC07C'
ZSH_HIGHLIGHT_STYLES[bracket-level-3]='fg=#D3869B'
ZSH_HIGHLIGHT_STYLES[bracket-level-4]='fg=#FABD2F'
ZSH_HIGHLIGHT_STYLES[bracket-error]='fg=#FB4934'
ZSH_HIGHLIGHT_STYLES[cursor-matchingbracket]='fg=#FABD2F,bold'

ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets)
export ZSH_HIGHLIGHT_HIGHLIGHTERS_DIR=/opt/homebrew/share/zsh-syntax-highlighting/highlighters

if [ -f /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]; then
  source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
