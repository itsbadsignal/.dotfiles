[[ $- != *i* ]] && return

export XDG_CONFIG_HOME=$HOME/.config XDG_DATA_HOME=$HOME/.local/share
export XDG_STATE_HOME=$HOME/.local/state XDG_CACHE_HOME=$HOME/.cache
export EDITOR=nvim VISUAL=nvim PAGER=less
export PATH=$HOME/.local/bin:$PATH
export NOTES=$HOME/notes

set -o vi
shopt -s histappend checkwinsize autocd globstar
mkdir -p "$XDG_STATE_HOME/bash"
HISTFILE=$XDG_STATE_HOME/bash/history HISTSIZE=50000 HISTFILESIZE=100000
HISTCONTROL=ignoreboth:erasedups
PROMPT_COMMAND='history -a'

. /usr/share/bash-completion/bash_completion
. /usr/share/fzf/key-bindings.bash # Ctrl-R history, Ctrl-T files
. /usr/share/fzf/completion.bash

__git_branch() { git branch --show-current 2>/dev/null | sed 's/.*/ (&)/'; }
PS1='\[\e[1m\]\W\[\e[0m\]$(__git_branch) \$ '

alias v=nvim ls='ls --color=auto' ll='ls -lah' g=git lg=lazygit
bind -m vi-insert '"\C-l": clear-screen'

zet() { # zet "title words" opens a new inbox note
  local f="$NOTES/0-inbox/$(date +%Y%m%d%H%M)-${*// /-}.md"
  printf -- '---\ntags: [inbox]\ncreated: %s\n---\n# %s\n\n' "$(date -Iminutes)" "$*" >"$f"
  nvim "$f"
}

# --- blog: miguelc.space (itsbadsignal/website) --------------------------
# post "Title"          new draft in $SITE/drafts/, opens nvim
# post-edit [slug]      reopen a draft (fzf picker without a slug)
# post-ls               list drafts and published posts
# post-publish [slug]   draft -> content/posts, date=today, build, preview, push
export SITE="${SITE:-$HOME/code/website}"

_post_slug() {
  printf '%s' "$1" | LC_ALL=C.UTF-8 iconv -f utf-8 -t ascii//TRANSLIT 2>/dev/null |
    tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g'
}

_post_pick() { # $1 = dir; prints a slug
  ls "$1"/*.html 2>/dev/null | xargs -rn1 basename | sed 's/\.html$//' | fzf --prompt='post> '
}

post() {
  local title="$*" slug desc tags file
  [[ -z $title ]] && read -rp 'Title: ' title
  [[ -z $title ]] && {
    echo 'post: title required' >&2; return 1
  }
  slug=$(_post_slug "$title")
  file="$SITE/drafts/$slug.html"
  if [[ -e $file || -e $SITE/content/posts/$slug.html ]]; then
    echo "post: '$slug' already exists" >&2; return 1
  fi
  read -rp 'Description (one sentence): ' desc
  read -rp 'Tags (comma-separated): ' tags
  tags=$(printf '%s' "$tags" | tr '[:upper:]' '[:lower:]' |
    sed -E 's/ *, */,/g; s/^ +| +$//g; s/ +/-/g; s/,+$//; s/,/, /g')
  mkdir -p "$SITE/drafts"
  grep -qx 'drafts/' "$SITE/.gitignore" 2>/dev/null || echo 'drafts/' >>"$SITE/.gitignore"
  {
    printf '<!--\n'
    printf 'title: %s\n' "$title"
    printf 'description: %s\n' "${desc:-TODO}"
    printf 'date: %s\n' "$(date +%F)"
    [[ -n $tags ]] && printf 'tags: %s\n' "$tags"
    printf -- '-->\n'
    printf '<p>TODO</p>\n\n<h2>TODO</h2>\n\n<p></p>\n'
  } >"$file"
  echo "draft: $file  ->  /blog/$slug/"
  nvim + "$file"
}

post-edit() {
  local slug="${1:-$(_post_pick "$SITE/drafts")}"
  [[ -n $slug ]] && nvim "$SITE/drafts/$slug.html"
}

post-ls() {
  echo '== drafts'
  ls "$SITE/drafts" 2>/dev/null | sed 's/\.html$//; s/^/  /'
  echo '== published'
  for f in "$SITE"/content/posts/*.html; do
    [[ -e $f ]] || continue
    printf '  %s  %s\n' "$(sed -n 's/^date: //p' "$f" | head -1)" "$(basename "$f" .html)"
  done | sort -r
}

post-publish() {
  local slug="${1:-$(_post_pick "$SITE/drafts")}" src dst pid ans
  [[ -z $slug ]] && return 1
  src="$SITE/drafts/$slug.html"
  dst="$SITE/content/posts/$slug.html"
  [[ -f $src ]] || {
    echo "post-publish: no draft $src" >&2; return 1
  }
  if grep -q 'TODO' "$src"; then
    echo "post-publish: '$slug' still contains TODO" >&2; return 1
  fi
  (
    cd "$SITE" || exit 1
    sed -i 's/\r$//' "$src"                            # build needs LF endings
    sed -i "0,/^date: .*/s//date: $(date +%F)/" "$src" # publish date = today
    mv "$src" "$dst"
    node build.mjs || {
      mv "$dst" "$src"; exit 1
    }
    python3 -m http.server 8000 >/dev/null 2>&1 &
    pid=$!
    echo "preview: http://localhost:8000/blog/$slug/"
    read -rp 'Push to main? [y/N] ' ans
    kill "$pid" 2>/dev/null
    if [[ $ans == [yY] ]]; then
      git add -A
      git commit -m "Post: $(sed -n 's/^title: //p' "$dst" | head -1)"
      git push origin main
    else
      mv "$dst" "$src" # back to drafts, undo the build
      rm -rf "blog/$slug"
      git checkout -- index.html rss.xml sitemap.xml blog tags 2>/dev/null
      git clean -fdq blog tags
      echo "kept as draft: $src"
    fi
  )
}
alias dots='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
alias dots='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
alias dots='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
