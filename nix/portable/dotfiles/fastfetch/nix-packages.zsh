#!/run/current-system/sw/bin/zsh -f
# Nix store profiles are immutable. Their resolved paths identify package counts.
emulate -L zsh
setopt no_aliases
local fastfetch_bin=${commands[fastfetch]:A}
local cache_dir=${XDG_CACHE_HOME:-$HOME/.cache}/fastfetch
local cache_file=$cache_dir/nix-package-count
local cache_key=$fastfetch_bin profile cached_key counts output
local -a profiles
profiles=(/run/current-system /etc/profiles/per-user/$USER "$HOME/.nix-profile"
          /nix/var/nix/profiles/default ${(z)NIX_PROFILES})
typeset -U profiles
for profile in $profiles; do
  cache_key+=$'\t'"$profile=${profile:A}"
done
if [[ -r $cache_file ]]; then
  { IFS= read -r cached_key && IFS= read -r counts } < "$cache_file"
  if [[ $cached_key == $cache_key && -n $counts ]]; then
    print -r -- "$counts"
    exit 0
  fi
fi
# Ask native Fastfetch only when a profile or its Fastfetch binary has changed.
output=$("$fastfetch_bin" --config none --logo none --structure packages --pipe true) || exit $?
[[ $output == 'Packages: '* ]] || exit 1
counts=${output#Packages: }
[[ -n $counts ]] || exit 1
if command mkdir -p -- "$cache_dir" 2>/dev/null; then
  local pending=$cache_file.$$.tmp
  if { print -r -- "$cache_key"; print -r -- "$counts" } > "$pending" 2>/dev/null; then
    command mv -f -- "$pending" "$cache_file" 2>/dev/null
  fi
fi
print -r -- "$counts"
