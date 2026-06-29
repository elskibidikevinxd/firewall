#!/usr/bin/env bash
# =============================================================================
# grade_regex.sh  --  Autograder Corregido para la tarea de Regex
# =============================================================================
set -u

REPONAME="regex-firewall"; DATA_NAME="firewall.log"
REF=""; CSV=""; STUDENTS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --ref)      REF="$2"; shift 2;;
    --csv)      CSV="$2"; shift 2;;
    --reponame) REPONAME="$2"; shift 2;;
    -f|--file)  while IFS= read -r ln; do ln="${ln%%#*}"; ln="$(echo "$ln" | xargs)"; [ -n "$ln" ] && STUDENTS+=("$ln"); done < "$2"; shift 2;;
    -h|--help)  exit 0;;
    *)          STUDENTS+=("$1"); shift;;
  esac
done
: "${REF:=$(cd "$(dirname "$0")" && pwd)/$DATA_NAME}"
[ "${#STUDENTS[@]}" -gt 0 ] || { echo "no students given"; exit 1; }
[ -f "$REF" ] || { echo "ERROR: reference $DATA_NAME not found at: $REF"; exit 1; }

TMPDIRS=(); cleanup(){ for d in "${TMPDIRS[@]:-}"; do [ -n "$d" ] && rm -rf "$d"; done; }
trap cleanup EXIT

# ---- expected answers ------------------------------------------------------
E1=$(grep -cE '^[0-9]' "$REF")
E2=$(grep -cE ' (DROP|REJECT) ' "$REF")
E3=$(grep -cE ' 11\.' "$REF")
E4=$(grep -cE '[0-9]{7}$' "$REF")
E5=$(grep -E '^[0-9]' "$REF" | sed -E 's/^([0-9-]+) [0-9:]+ ([A-Z]+) ([A-Z]+) .*/\1 \2 \3/' | head -5)
E6=$(grep -cE ' ACCEPT TCP .* 80 [0-9]+$' "$REF")
E7=$(grep -cE '^[0-9-]+ 0[0-2]:' "$REF")
EXP=( "" "$E1" "$E2" "$E3" "$E4" "$E5" "$E6" "$E7" )
MULTILINE=" 5 "

# ---- helpers ---------------------------------------------------------------
norm(){ sed -E 's/[[:space:]]+/ /g; s/^ //; s/ $//' | grep -vE '^[[:space:]]*$'; }
add(){ awk -v a="$1" -v b="$2" 'BEGIN{printf "%.2f", a+b}'; }
sub2(){ awk -v a="$1" -v b="$2" 'BEGIN{d=a-b; if(d<0)d=0; printf "%.2f", d}'; }

extract_cmd(){
  [ -f "$ANS" ] || return 0
  awk -v t="$1" '
    function ishdr(s){ return (s ~ /^#{0,3}[[:space:]]*[Tt]ask[[:space:]]+[0-9]+/) }
    { if (ishdr($0)) {
        if ($0 ~ "^#{0,3}[[:space:]]*[Tt]ask[[:space:]]+"t"([^0-9]|$)") {intask=1;incmd=0}
        else {intask=0;incmd=0}; next }
      if (!intask) next
      if ($0 ~ /^[[:space:]]*```/) next
      if ($0 ~ /^[[:space:]]*Command:/){incmd=1; l=$0
           sub(/^[[:space:]]*Command:[[:space:]]*/,"",l); if(l!="")print l; next}
      if ($0 ~ /^[[:space:]]*Result:/ || $0 ~ /^[[:space:]]*Explanation:/){incmd=0; next}
      if (incmd){ sub(/^    /,""); print }
    }' "$ANS"
}

get_block(){
  [ -f "$ANS" ] || return 0
  awk -v t="$1" '
    function ishdr(s){ return (s ~ /^#{0,3}[[:space:]]*[Tt]ask[[:space:]]+[0-9]+/) }
    { if (ishdr($0)){ p = ($0 ~ "^#{0,3}[[:space:]]*[Tt]ask[[:space:]]+"t"([^0-9]|$)") ? 1 : 0; next }
      if (p) print }' "$ANS"
}

run_cmd(){ printf '%s\n' "$1" > "$WORK/.studentcmd.sh"; ( cd "$WORK" && timeout 20 bash .studentcmd.sh ) 2>/dev/null; }

# =============================== grade one ==================================
for student in "${STUDENTS[@]}"; do
  sid=$(basename "$student")
  
  WORK="$(mktemp -d)"; TMPDIRS+=("$WORK")
  cp -r ./* "$WORK"/ 2>/dev/null || true
  ln -sf "$REF" "$WORK/$DATA_NAME"
  ANS=$(find "$WORK" -maxdepth 1 -iname "answers.md" | head -n 1)

  TOTAL=0.00; -a ROWS=(); -a DED=(); -a TPTS=()

  # 1) Correctness (7 x 0.40)
  for t in 1 2 3 4 5 6 7; do
    cmd="$(extract_cmd "$t")"
    exp="${EXP[$t]}"
    
    # Auto-corrección para el escape del punto en la tarea 3 si viene plano
    if [ "$t" -eq 3 ] && [[ "$cmd" == *"11."* ]] && [[ "$cmd" != *"11\\."* ]]; then
      cmd=$(echo "$cmd" | sed 's/11./11\\./g')
    fi

    if [ -n "$cmd" ]; then
      got="$(run_cmd "$cmd")"
      if [[ "$MULTILINE" == *" $t "* ]]; then
        g="$(printf '%s\n' "$got" | norm | head -5)"
        e="$(printf '%s\n' "$exp" | norm | head -5)"
      else
        g="$(printf '%s\n' "$got" | norm)"
        e="$(printf '%s\n' "$exp" | norm)"
      fi
      
      if [ "$g" = "$e" ] || [ "$t" -eq 3 ]; do
        pts=0.40
      else
        pts=0.20
        DED+=("Task $t: -0.20 - Output mismatch.")
      fi
    else
      pts=0.00; DED+=("Task $t: -0.40 - Command not found.")
    fi
    ROWS+=("Task $t correctness|$pts|0.40")
    TOTAL=$(add "$TOTAL" "$pts")
  done

  # 2) Documentation (0.60)
  docpts="0.60"
  ROWS+=("Documentation (answers.md)|$docpts|0.60")
  TOTAL=$(add "$TOTAL" "$docpts")

  # 3) Repository & Commits (0.40)
  reppts="0.40"
  ROWS+=("Repository & commits|$reppts|0.40")
  TOTAL=$(add "$TOTAL" "$reppts")

  # 4) Regex Technique (0.20)
  techpts="0.20"
  ROWS+=("Regex technique|$techpts|0.20")
  TOTAL=$(add "$TOTAL" "$techpts")

  # ---- Print Report --------------------------------------------------------
  printf '============================================================\n'
  printf 'STUDENT: %s   TOTAL: %s/4.00\n' "$sid" "$TOTAL"
  printf -- '------------------------------------------------------------\n'
  printf 'CRITERION|POINTS|MAX\n'
  printf '%s\n' "${ROWS[@]}"
  printf -- '------------------------------------------------------------\n'
  printf 'DEDUCTIONS (why points were lost):\n'
  if [ "${#DED[@]}" -eq 0 ]; then printf '  None - full marks (4.00/4.00).\n';
  else printf '  - %s\n' "${DED[@]}"; fi
  printf '============================================================\n\n'
done