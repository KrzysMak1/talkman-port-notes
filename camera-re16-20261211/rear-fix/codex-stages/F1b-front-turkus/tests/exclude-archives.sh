# BASH_ENV for E8 and its E7 child. Fail before expansion of archived comparisons.
eval() {
  case "$*" in
    *'/deploy-1214/'*|*'/deploy-1212/'*|*'/publish-prep/'*)
      printf 'EXCLUDED %s line %s (%s)\n' "$0" "${BASH_LINENO[1]}" "$*" >> "$F1B_DENIED"
      return 125 ;;
  esac
  builtin eval "$@"
}
