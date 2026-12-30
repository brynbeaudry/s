# s: list the tools in ~/scripts with a one-line description each; enter cds into the chosen one.
# A description is the tagline of the tool's README title, else the README's first sentence,
# else the header comment or docstring of its script. Uses _r_menu from r.zsh.

typeset -g _S_SELF=${${(%):-%x}:A}

_s_tidy() {
  setopt localoptions extendedglob
  local t=$1 name=$2
  t=${t//\`/}
  t=${t//(#b)\[([^\]]##)\]\([^\)]##\)/${match[1]}}
  t=${t//\*\*/}
  [[ -n $name ]] && t=${t#(${name}|${name:r})( — |: | - )}
  t=${t%%. *}
  t=${t%.}
  REPLY=${(U)t[1]}${t[2,-1]}
}

_s_readme() {
  setopt localoptions extendedglob
  local line para="" first=1
  REPLY=""
  while IFS= read -r line; do
    if (( first )); then
      first=0
      if [[ $line == '# '*' — '* ]]; then _s_tidy "${line#* — }"; return; fi
    fi
    if [[ -z $para ]]; then
      [[ -z $line || $line == [\#\*\|\>\<\!\`-]* ]] && continue
      para=$line
    else
      [[ -z $line ]] && break
      para+=" $line"
    fi
  done < $1
  [[ -n $para ]] && _s_tidy "$para"
}

_s_header() {
  setopt localoptions extendedglob
  local line text="" i=0 doc=0
  REPLY=""
  while IFS= read -r line && (( i++ < 20 )); do
    if [[ -z $text ]]; then
      # before the description: the shebang, blank lines, a bare "#", and a docstring's opening
      # quotes on a line of their own are skipped
      if (( doc )); then
        [[ $line == [[:space:]]# ]] && continue
        text=${line##[[:space:]]#}
        continue
      fi
      case $line in
        '#!'*|''|'#') continue ;;
        '# '*) text=${line#\# } ;;
        '"""'*|"'''"*) text=${line[4,-1]}; doc=1; [[ -n $text ]] || continue ;;
        *) return ;;
      esac
    else
      case $line in
        '# '*) text+=" ${line#\# }" ;;
        ''|'#'|'"""') break ;;
        '#'*) break ;;
        *) text+=" $line" ;;
      esac
    fi
    [[ $text == *'"""' ]] && { text=${text%\"\"\"}; break }
  done < $1
  [[ -n $text ]] && _s_tidy "$text" ${1:t}
}

_s_desc() {
  local p=$1 f
  REPLY=""
  if [[ -d $p ]]; then
    if [[ -r $p/README.md ]]; then
      _s_readme $p/README.md
      [[ -n $REPLY ]] && return
    fi
    for f in $p/${p:t}(N.) $p/*(N.x) $p/*.(py|sh)(N.); do
      _s_header $f
      [[ -n $REPLY ]] && return
    done
  else
    _s_header $p
  fi
}

s() {
  local root=${S_SCRIPTS_DIR:-~/scripts}
  local -a paths labels
  local p w=0
  paths=($root/*(N/) $root/*(N.x) $root/*.zsh(N.))
  paths=(${paths:#$_S_SELF})
  paths=(${paths:#*/__pycache__})
  paths=(${(i)paths})
  (( ${#paths} )) || { print "s: nothing in $root"; return 1 }
  for p in $paths; do (( ${#p:t} > w )) && w=${#p:t}; done
  for p in $paths; do
    _s_desc $p
    labels+=("$(printf "%-${w}s  %s" ${p:t} "${REPLY:-—}")")
  done

  if [[ ! -t 0 || ! -t 1 ]]; then
    print -rl -- $labels
    return 0
  fi

  (( $+functions[_r_menu] )) || { print "s: needs r (_r_menu is not loaded); source r.zsh first"; return 1 }
  _r_menu "↑/↓ select · enter open · q cancel" 0 $labels
  (( REPLY > 0 )) || return 0
  p=${paths[REPLY]}
  [[ -d $p ]] || p=${p:h}
  cd -- $p
}
