#!/usr/bin/env bash
# Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE.
#
# AI-GCE scripted comparators — computes the deterministic half of the drift scan.
#
# Emits one `gce-comparator/1` JSON Lines envelope per governed element on stdout.
# Contract, statuses and determinism rules: ai-gce-rule-details/drift/comparator-execution.md
# Per-type `check:` declarations: ./README.md
#
# Guarantees (all enforced by the golden-workspace harness):
#   * READ-ONLY  — never writes into the workspace; output goes to stdout.
#   * OFFLINE    — never opens a network connection.
#   * DETERMINISTIC — no clock reads, no absolute paths, everything sorted. A
#                    time-dependent verdict takes its date via --as-of (an input,
#                    never a clock read) so runs stay byte-identical.
#
# Requires: bash 3.2+, POSIX awk, grep, sed, sort, find. No installs.
# Sibling: gce-comparators.ps1 (feature-equivalent — mirror every change).

set -u
LC_ALL=C
export LC_ALL

SCHEMA="gce-comparator/1"
ROOT="."
BASELINE=""
MANIFEST=""
ONLY_TYPE="all"
ONLY_ELEMENT=""
SRC_DIR="src"
AS_OF=""

SCRIPTED_TYPES="component-boundary technology-choice api-contract data-model data-ownership design-token naming-convention infrastructure GOV-TT-008 GOV-TT-009 GOV-TT-010"
SCAN_EXTENSIONS="ts tsx js jsx mjs cjs py java cs go rb php kt swift rs"

usage() {
  cat >&2 <<'USAGE'
Usage: gce-comparators.sh --baseline <baseline-manifest.yaml> [options]

  --root <dir>          Workspace root the paths are relative to (default: .)
  --baseline <file>     REQUIRED. The governed surface to measure against.
  --manifest <file>     .governance/workspace-manifest.yaml (for paths.src). Optional.
  --type <type|all>     Run one comparator type only (default: all).
  --element <id>        Run one governed element only.
  --as-of <YYYY-MM-DD>  Comparison date for time-dependent verdicts (default: today).
  --list-types          Print the scripted types and exit.
  -h | --help           This text.

Exit codes: 0 = every selected element produced an envelope (findings included).
            2 = the run itself could not happen (bad arguments, unreadable baseline).
A drift finding is a successful measurement and NEVER changes the exit code.
USAGE
}

die() { printf '%s\n' "gce-comparators: $1" >&2; exit 2; }
warn() { printf '%s\n' "gce-comparators: $1" >&2; }

while [ $# -gt 0 ]; do
  case "$1" in
    --root)      ROOT="${2:-}"; shift 2 ;;
    --baseline)  BASELINE="${2:-}"; shift 2 ;;
    --manifest)  MANIFEST="${2:-}"; shift 2 ;;
    --type)      ONLY_TYPE="${2:-}"; shift 2 ;;
    --element)   ONLY_ELEMENT="${2:-}"; shift 2 ;;
    --as-of)     AS_OF="${2:-}"; shift 2 ;;
    --list-types) printf '%s\n' $SCRIPTED_TYPES; exit 0 ;;
    -h|--help)   usage; exit 0 ;;
    *)           usage; die "unknown argument: $1" ;;
  esac
done

# The comparison date for time-dependent verdicts (today only GOV-TT-010). Defaults
# to today; the golden-workspace harness pins it so a fixture's frozen expectation
# never rots as the calendar passes a seeded date. See drift/comparator-execution.md
# §Determinism rule 1 — an injected date is an input, not a clock read.
[ -n "$AS_OF" ] || AS_OF="$(date +%Y-%m-%d)"
printf '%s' "$AS_OF" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' || die "--as-of must be a YYYY-MM-DD date, got: $AS_OF"

[ -n "$BASELINE" ] || { usage; die "--baseline is required"; }
[ -f "$BASELINE" ] || die "baseline not readable: $BASELINE"
[ -d "$ROOT" ] || die "workspace root not a directory: $ROOT"

ROOT="${ROOT%/}"
[ -n "$ROOT" ] || ROOT="/"

TMP="$(mktemp -d 2>/dev/null || mktemp -d -t gcecmp)" || die "cannot create temp dir"
trap 'rm -rf "$TMP"' EXIT INT TERM

# ─────────────────────────────────────────────────────────────────────────────
# JSON emission
# ─────────────────────────────────────────────────────────────────────────────

json_escape() {
  printf '%s' "$1" | awk '
    BEGIN { RS="\a"; ORS="" }
    {
      gsub(/\\/, "\\\\")
      gsub(/"/, "\\\"")
      gsub(/\t/, "\\t")
      gsub(/\r/, "\\r")
      gsub(/\n/, "\\n")
      print
    }'
}

# json_array <pipe-separated list> — emits a sorted JSON string array.
json_array() {
  _ja_items="${1:-}"
  if [ -z "$_ja_items" ]; then printf '[]'; return; fi
  printf '['
  _ja_first=1
  printf '%s' "$_ja_items" | tr '|' '\n' | grep -v '^$' | sort | while IFS= read -r _ja_it; do
    [ $_ja_first -eq 1 ] || printf ','
    printf '"%s"' "$(json_escape "$_ja_it")"
    _ja_first=0
  done | awk 'BEGIN{RS="\a";ORS=""} {gsub(/\]\[/,""); print}'
  printf ']'
}

# emit <type> <elementId> <status> <factsJSON> <reason>
emit() {
  _e_type="$1"; _e_id="$2"; _e_status="$3"; _e_facts="$4"; _e_reason="${5:-}"
  printf '{"schema":"%s","type":"%s","elementId":"%s","status":"%s","facts":%s' \
    "$SCHEMA" "$(json_escape "$_e_type")" "$(json_escape "$_e_id")" "$_e_status" "$_e_facts"
  if [ "$_e_status" != "pass" ]; then
    printf ',"reason":"%s"' "$(json_escape "$_e_reason")"
  fi
  printf '}\n'
}

emit_unmeasurable() { emit "$1" "$2" "unmeasurable" "{}" "$3"; }

# ─────────────────────────────────────────────────────────────────────────────
# Baseline parsing — a deliberately constrained YAML subset.
#
# Supported: 2-space-indented block mappings, `- elementId:` element openers,
#            a nested `check:` block with scalar / inline-list / block-list values.
# Anything outside the subset yields `parse-failed` for that element — never a pass.
#
# Record stream (tab-separated), written to $TMP/records:
#   E <elementId> <type> <locked> <provenance>
#   C <elementId> <checkKey> <value1|value2|…>
# ─────────────────────────────────────────────────────────────────────────────

awk '
  function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  function unquote(s) {
    s = trim(s)
    if (s ~ /^".*"$/) { s = substr(s, 2, length(s) - 2) }
    else if (s ~ /^'"'"'.*'"'"'$/) { s = substr(s, 2, length(s) - 2) }
    return s
  }
  function flatten_list(s,   n, i, out, parts) {
    s = trim(s)
    if (s ~ /^\[.*\]$/) { s = substr(s, 2, length(s) - 2) }
    n = split(s, parts, ",")
    out = ""
    for (i = 1; i <= n; i++) {
      p = unquote(parts[i])
      if (p != "") { out = (out == "" ? p : out "|" p) }
    }
    return out
  }
  function indent_of(line,   m) { match(line, /^[ ]*/); return RLENGTH }
  function flushcheck() {
    if (curelem != "" && checkkey != "") {
      print "C", curelem, checkkey, checkval
      checkkey = ""; checkval = ""
    }
  }
  BEGIN { OFS = "\t"; curelem = ""; incheck = 0; checkkey = ""; checkval = ""; checkindent = -1 }
  /^[ \t]*#/ { next }
  /^[ \t]*$/ { next }
  {
    line = $0
    sub(/\r$/, "", line)
    ind = indent_of(line)
    body = trim(line)

    # --- new element ---
    if (body ~ /^- +elementId:/) {
      flushcheck()
      if (curelem != "") { print "E", curelem, etype, elocked, eprov }
      curelem = unquote(substr(body, index(body, ":") + 1))
      etype = ""; elocked = "true"; eprov = ""
      incheck = 0; checkindent = -1
      next
    }
    if (curelem == "") { next }

    # --- inside the check block ---
    if (incheck) {
      if (ind <= checkindent) { flushcheck(); incheck = 0 }
      else {
        if (body ~ /^- /) {
          v = unquote(substr(body, 3))
          if (v != "") { checkval = (checkval == "" ? v : checkval "|" v) }
          next
        }
        if (body ~ /^[A-Za-z_][A-Za-z0-9_]*:/) {
          flushcheck()
          checkkey = substr(body, 1, index(body, ":") - 1)
          checkval = flatten_list(substr(body, index(body, ":") + 1))
          next
        }
        next
      }
    }

    # --- element-level keys ---
    if (body ~ /^check:/) { incheck = 1; checkindent = ind; checkkey = ""; checkval = ""; next }
    if (body ~ /^type:/)       { etype   = unquote(substr(body, index(body, ":") + 1)); next }
    if (body ~ /^locked:/)     { elocked = unquote(substr(body, index(body, ":") + 1)); next }
    if (body ~ /^provenance:/) { eprov   = unquote(substr(body, index(body, ":") + 1)); next }
  }
  END {
    flushcheck()
    if (curelem != "") { print "E", curelem, etype, elocked, eprov }
  }
' "$BASELINE" > "$TMP/records" 2>/dev/null || die "baseline parse failed: $BASELINE"

# paths.src from the workspace manifest (single shallow lookup; default "src")
if [ -n "$MANIFEST" ] && [ -f "$MANIFEST" ]; then
  _src="$(awk '
    /^[ \t]*src:[ \t]*/ {
      v = $0; sub(/^[^:]*:[ \t]*/, "", v); gsub(/^["'"'"']|["'"'"']$|\r/, "", v)
      gsub(/^[ \t]+|[ \t]+$/, "", v)
      if (v != "") { print v; exit }
    }' "$MANIFEST" 2>/dev/null)"
  [ -n "${_src:-}" ] && SRC_DIR="${_src%/}"
elif [ -n "$MANIFEST" ]; then
  warn "manifest not readable, using default paths.src=$SRC_DIR: $MANIFEST"
fi

get_check() {
  awk -F'\t' -v id="$1" -v key="$2" '$1=="C" && $2==id && $3==key { print $4; exit }' "$TMP/records"
}

is_scripted_type() {
  for _t in $SCRIPTED_TYPES; do [ "$_t" = "$1" ] && return 0; done
  return 1
}

# rel <absolute-or-root-prefixed path> — strips the root prefix (determinism rule 2)
rel() { printf '%s' "${1#$ROOT/}"; }

# find_files <dir> — deterministic, extension-filtered file list
find_files() {
  _ff_dir="$1"
  [ -d "$_ff_dir" ] || return 0
  _ff_expr=""
  for _ext in $SCAN_EXTENSIONS; do
    _ff_expr="$_ff_expr -o -name *.$_ext"
  done
  # shellcheck disable=SC2086
  find "$_ff_dir" -type f \( ${_ff_expr# -o } \) 2>/dev/null | sort
}

# count_items <pipe-separated list> — 0 for an empty list (never an empty or doubled value)
count_items() {
  [ -n "${1:-}" ] || { printf '0'; return; }
  printf '%s' "$1" | tr '|' '\n' | awk 'NF { n++ } END { print n + 0 }'
}

count_unscanned() {
  _cu_dir="$1"
  [ -d "$_cu_dir" ] || { printf '0'; return; }
  _cu_all=$(find "$_cu_dir" -type f 2>/dev/null | wc -l | tr -d ' ')
  _cu_known=$(find_files "$_cu_dir" | wc -l | tr -d ' ')
  printf '%s' "$((_cu_all - _cu_known))"
}

# ─────────────────────────────────────────────────────────────────────────────
# Comparators
# ─────────────────────────────────────────────────────────────────────────────

cmp_component_boundary() {
  _id="$1"
  _modules="$(get_check "$_id" modules)"
  [ -n "$_modules" ] || { emit_unmeasurable "component-boundary" "$_id" "no-check-declaration: the element declares no modules to compare"; return; }
  _allowed="$(get_check "$_id" allowedEdges)"
  _srcroot="$ROOT/$SRC_DIR"

  _missing=""; _present=""; _declared=0
  for _m in $(printf '%s' "$_modules" | tr '|' '\n' | sort); do
    _declared=$((_declared + 1))
    if [ -d "$_srcroot/$_m" ]; then _present="$_present|$_m"; else _missing="$_missing|$_m"; fi
  done
  _missing="${_missing#|}"; _present="${_present#|}"

  if [ -n "$_missing" ]; then
    emit "component-boundary" "$_id" "fail" \
      "{\"declaredModules\":$_declared,\"missingModules\":$(json_array "$_missing")}" \
      "artifact-absent: $(printf '%s' "$_missing" | tr '|' ' ') declared but not present under $SRC_DIR/"
    return
  fi

  _edges=""; _unscanned=0
  for _m in $(printf '%s' "$_present" | tr '|' '\n' | sort); do
    _unscanned=$((_unscanned + $(count_unscanned "$_srcroot/$_m")))
    for _other in $(printf '%s' "$_present" | tr '|' '\n' | sort); do
      [ "$_m" = "$_other" ] && continue
      # an edge the baseline explicitly allows is not a violation
      if printf '%s' "$_allowed" | tr '|' '\n' | grep -qxF -- "$_m->$_other" 2>/dev/null; then continue; fi
      _pat="(^|[^A-Za-z0-9_])${_other}([^A-Za-z0-9_]|$)"
      find_files "$_srcroot/$_m" | while IFS= read -r _f; do
        grep -nE '^[[:space:]]*(import|from|require|using|include|use)[[:space:](]' "$_f" 2>/dev/null \
          | grep -E "$_pat" \
          | cut -d: -f1 \
          | while IFS= read -r _ln; do
              printf '%s -> %s at %s:%s\n' "$_m" "$_other" "$(rel "$_f")" "$_ln"
            done
      done
    done
  done > "$TMP/edges"
  _edges="$(sort "$TMP/edges" 2>/dev/null | tr '\n' '|' | sed 's/|$//')"

  _edgecount=$(count_items "$_edges")
  if [ "${_edgecount:-0}" -gt 0 ]; then
    emit "component-boundary" "$_id" "fail" \
      "{\"declaredModules\":$_declared,\"modulesFound\":$_declared,\"unscannedFiles\":$_unscanned,\"crossBoundaryEdges\":$(json_array "$_edges")}" \
      "$_edgecount import(s) cross a declared module boundary"
  else
    emit "component-boundary" "$_id" "pass" \
      "{\"declaredModules\":$_declared,\"modulesFound\":$_declared,\"unscannedFiles\":$_unscanned,\"crossBoundaryEdges\":[]}"
  fi
}

detect_manifest_file() {
  for _c in package.json pyproject.toml requirements.txt pom.xml Cargo.toml go.mod build.gradle; do
    [ -f "$ROOT/$_c" ] && { printf '%s' "$_c"; return 0; }
  done
  return 1
}

extract_dependencies() {
  _dep_file="$1"
  case "$_dep_file" in
    *package.json)   sed -n '/"\(dependencies\|devDependencies\|peerDependencies\)"[[:space:]]*:/,/}/p' "$ROOT/$_dep_file" 2>/dev/null | grep -oE '"[^"]+"[[:space:]]*:[[:space:]]*"' | sed 's/"[[:space:]]*:[[:space:]]*"$//; s/^"//' ;;
    *pyproject.toml) grep -oE '^[[:space:]]*[A-Za-z0-9_.-]+[[:space:]]*=' "$ROOT/$_dep_file" 2>/dev/null | sed 's/[[:space:]]*=$//; s/^[[:space:]]*//' ;;
    *requirements.txt) grep -vE '^[[:space:]]*(#|$)' "$ROOT/$_dep_file" 2>/dev/null | sed 's/[<>=!~;].*$//; s/[[:space:]]//g' ;;
    *pom.xml)        grep -oE '<artifactId>[^<]+</artifactId>' "$ROOT/$_dep_file" 2>/dev/null | sed 's/<[^>]*>//g' ;;
    *Cargo.toml)     sed -n '/^\[dependencies\]/,/^\[/p' "$ROOT/$_dep_file" 2>/dev/null | grep -oE '^[A-Za-z0-9_-]+' ;;
    *go.mod)         grep -oE '^[[:space:]]+[a-z0-9./-]+ v' "$ROOT/$_dep_file" 2>/dev/null | sed 's/ v$//; s/^[[:space:]]*//' ;;
    *build.gradle)   grep -oE "['\"][A-Za-z0-9_.:-]+['\"]" "$ROOT/$_dep_file" 2>/dev/null | tr -d "'\"" ;;
    *) return 1 ;;
  esac
  return 0
}

cmp_technology_choice() {
  _id="$1"
  _declared_manifest="$(get_check "$_id" manifest)"
  _required="$(get_check "$_id" required)"
  _forbidden="$(get_check "$_id" forbidden)"

  if [ -z "$_required" ] && [ -z "$_forbidden" ]; then
    emit_unmeasurable "technology-choice" "$_id" "no-check-declaration: the element declares neither required nor forbidden dependencies"
    return
  fi

  if [ -n "$_declared_manifest" ]; then
    if [ ! -f "$ROOT/$_declared_manifest" ]; then
      emit "technology-choice" "$_id" "fail" "{\"manifest\":\"$(json_escape "$_declared_manifest")\"}" \
        "artifact-absent: the declared dependency manifest $_declared_manifest is not present"
      return
    fi
    _mf="$_declared_manifest"
  else
    _mf="$(detect_manifest_file)" || {
      emit_unmeasurable "technology-choice" "$_id" "unsupported-stack: no recognised dependency manifest found at the workspace root"
      return
    }
  fi

  extract_dependencies "$_mf" > "$TMP/deps" 2>/dev/null || {
    emit_unmeasurable "technology-choice" "$_id" "unsupported-stack: no dependency extraction rule for $_mf"
    return
  }
  sort -u "$TMP/deps" | grep -v '^$' > "$TMP/deps.sorted"
  if [ ! -s "$TMP/deps.sorted" ]; then
    emit_unmeasurable "technology-choice" "$_id" "parse-failed: $_mf yielded no readable dependency names"
    return
  fi

  _missing=""; _present_forbidden=""
  for _r in $(printf '%s' "$_required" | tr '|' '\n' | grep -v '^$' | sort); do
    grep -qxF -- "$_r" "$TMP/deps.sorted" || _missing="$_missing|$_r"
  done
  for _f in $(printf '%s' "$_forbidden" | tr '|' '\n' | grep -v '^$' | sort); do
    grep -qxF -- "$_f" "$TMP/deps.sorted" && _present_forbidden="$_present_forbidden|$_f"
  done
  _missing="${_missing#|}"; _present_forbidden="${_present_forbidden#|}"
  _depcount=$(wc -l < "$TMP/deps.sorted" | tr -d ' ')

  _facts="{\"manifest\":\"$(json_escape "$_mf")\",\"dependenciesRead\":$_depcount,\"missingRequired\":$(json_array "$_missing"),\"forbiddenPresent\":$(json_array "$_present_forbidden")}"
  if [ -n "$_missing" ] || [ -n "$_present_forbidden" ]; then
    emit "technology-choice" "$_id" "fail" "$_facts" \
      "declared stack not honoured in $_mf (missing: $(printf '%s' "${_missing:-none}" | tr '|' ' '); undeclared present: $(printf '%s' "${_present_forbidden:-none}" | tr '|' ' '))"
  else
    emit "technology-choice" "$_id" "pass" "$_facts"
  fi
}

cmp_api_contract() {
  _id="$1"
  _spec="$(get_check "$_id" spec)"
  _versioning="$(get_check "$_id" versioning)"
  _endpoints="$(get_check "$_id" endpoints)"

  if [ -z "$_spec" ]; then
    emit_unmeasurable "api-contract" "$_id" "no-check-declaration: the element names no API specification to compare against"
    return
  fi
  if [ ! -f "$ROOT/$_spec" ]; then
    emit "api-contract" "$_id" "fail" "{\"spec\":\"$(json_escape "$_spec")\"}" \
      "artifact-absent: the declared API specification $_spec is not present"
    return
  fi

  awk '
    /^[ \t]*paths:[ \t]*$/ { inpaths = 1; next }
    inpaths && /^[^ \t#]/ { inpaths = 0 }
    inpaths && /^[ ]+\/[^:]*:[ \t]*$/ {
      p = $0; sub(/^[ ]+/, "", p); sub(/:[ \t]*$/, "", p); gsub(/\r/, "", p); print p
    }' "$ROOT/$_spec" 2>/dev/null | sort -u > "$TMP/paths"

  if [ ! -s "$TMP/paths" ]; then
    emit_unmeasurable "api-contract" "$_id" "parse-failed: no OpenAPI paths could be read from $_spec"
    return
  fi
  _found=$(wc -l < "$TMP/paths" | tr -d ' ')

  _missing=""
  for _e in $(printf '%s' "$_endpoints" | tr '|' '\n' | grep -v '^$' | sort); do
    grep -qxF -- "$_e" "$TMP/paths" || _missing="$_missing|$_e"
  done
  _missing="${_missing#|}"

  _vmismatch=""
  if [ -n "$_versioning" ]; then
    _uri_versioned=$(awk '/^\/v[0-9]+/ { n++ } END { print n + 0 }' "$TMP/paths")
    case "$_versioning" in
      uri-path) [ "$_uri_versioned" -eq "$_found" ] || _vmismatch="declared uri-path versioning, $((_found - _uri_versioned)) of $_found paths are unversioned" ;;
      header|none) [ "$_uri_versioned" -eq 0 ] || _vmismatch="declared $_versioning versioning, $_uri_versioned path(s) carry a URI version segment" ;;
      *) _vmismatch="" ;;
    esac
  fi

  _facts="{\"spec\":\"$(json_escape "$_spec")\",\"pathsFound\":$_found,\"missingEndpoints\":$(json_array "$_missing"),\"versioningDeclared\":\"$(json_escape "${_versioning:-unstated}")\"}"
  if [ -n "$_missing" ] || [ -n "$_vmismatch" ]; then
    _r="contract mismatch in $_spec"
    [ -n "$_missing" ] && _r="$_r; missing endpoint(s): $(printf '%s' "$_missing" | tr '|' ' ')"
    [ -n "$_vmismatch" ] && _r="$_r; $_vmismatch"
    emit "api-contract" "$_id" "fail" "$_facts" "$_r"
  else
    emit "api-contract" "$_id" "pass" "$_facts"
  fi
}

cmp_data_model() {
  _id="$1"
  _globs="$(get_check "$_id" schemaPaths)"
  _entities="$(get_check "$_id" entities)"
  _forbidden="$(get_check "$_id" forbiddenFields)"

  if [ -z "$_globs" ]; then
    emit_unmeasurable "data-model" "$_id" "no-check-declaration: the element names no schema location to read"
    return
  fi

  _absent=""; : > "$TMP/schema.files"
  for _g in $(printf '%s' "$_globs" | tr '|' '\n' | grep -v '^$' | sort); do
    if [ -d "$ROOT/$_g" ]; then
      find "$ROOT/$_g" -type f 2>/dev/null | sort >> "$TMP/schema.files"
    elif [ -f "$ROOT/$_g" ]; then
      printf '%s\n' "$ROOT/$_g" >> "$TMP/schema.files"
    else
      _absent="$_absent|$_g"
    fi
  done
  _absent="${_absent#|}"

  if [ -n "$_absent" ]; then
    emit "data-model" "$_id" "fail" "{\"missingSchemaPaths\":$(json_array "$_absent")}" \
      "artifact-absent: declared schema location(s) not present: $(printf '%s' "$_absent" | tr '|' ' ')"
    return
  fi
  if [ ! -s "$TMP/schema.files" ]; then
    emit_unmeasurable "data-model" "$_id" "parse-failed: the declared schema location(s) contain no files"
    return
  fi

  _filecount=$(wc -l < "$TMP/schema.files" | tr -d ' ')
  _missing=""; _found_forbidden=""
  for _e in $(printf '%s' "$_entities" | tr '|' '\n' | grep -v '^$' | sort); do
    if ! grep -rilE "(create[[:space:]]+table|entity|model|collection|schema)[^A-Za-z0-9_]+\"?\`?$_e\b" $(cat "$TMP/schema.files") >/dev/null 2>&1; then
      _missing="$_missing|$_e"
    fi
  done
  for _f in $(printf '%s' "$_forbidden" | tr '|' '\n' | grep -v '^$' | sort); do
    _fname="${_f##*.}"
    if grep -rilE "\b$_fname\b" $(cat "$TMP/schema.files") >/dev/null 2>&1; then
      _found_forbidden="$_found_forbidden|$_f"
    fi
  done
  _missing="${_missing#|}"; _found_forbidden="${_found_forbidden#|}"

  _facts="{\"schemaFilesRead\":$_filecount,\"missingEntities\":$(json_array "$_missing"),\"forbiddenFieldsPresent\":$(json_array "$_found_forbidden")}"
  if [ -n "$_missing" ] || [ -n "$_found_forbidden" ]; then
    emit "data-model" "$_id" "fail" "$_facts" \
      "schema diverges from the declared model (missing: $(printf '%s' "${_missing:-none}" | tr '|' ' '); undeclared: $(printf '%s' "${_found_forbidden:-none}" | tr '|' ' '))"
  else
    emit "data-model" "$_id" "pass" "$_facts"
  fi
}

# module_of <relative-path> — the owning module of a file, or "" when it sits outside paths.src.
# Mirrors component-boundary's attribution: the first path segment under paths.src.
module_of() {
  case "$1" in
    "$SRC_DIR"/*) _mo_rest="${1#"$SRC_DIR"/}"; printf '%s' "${_mo_rest%%/*}" ;;
    *) printf '' ;;
  esac
}

cmp_data_ownership() {
  _id="$1"
  _entity="$(get_check "$_id" entity)"
  _owner="$(get_check "$_id" ownedBy)"
  _writers="$(get_check "$_id" writersAllowed)"
  _globs="$(get_check "$_id" schemaPaths)"

  if [ -z "$_entity" ] || [ -z "$_owner" ]; then
    emit_unmeasurable "data-ownership" "$_id" "no-check-declaration: the element names no entity and owning context to compare"
    return
  fi
  [ -n "$_writers" ] || _writers="$_owner"
  [ -n "$_globs" ] || _globs="$SRC_DIR"

  _absent=""; : > "$TMP/own.files"
  for _g in $(printf '%s' "$_globs" | tr '|' '\n' | grep -v '^$' | sort); do
    if [ -d "$ROOT/$_g" ]; then
      find_files "$ROOT/$_g" >> "$TMP/own.files"
      find "$ROOT/$_g" -type f -name '*.sql' 2>/dev/null | sort >> "$TMP/own.files"
    elif [ -f "$ROOT/$_g" ]; then
      printf '%s\n' "$ROOT/$_g" >> "$TMP/own.files"
    else
      _absent="$_absent|$_g"
    fi
  done
  _absent="${_absent#|}"

  if [ -n "$_absent" ]; then
    emit "data-ownership" "$_id" "fail" "{\"missingSchemaPaths\":$(json_array "$_absent")}" \
      "artifact-absent: declared write-scope location(s) not present: $(printf '%s' "$_absent" | tr '|' ' ')"
    return
  fi
  sort -u "$TMP/own.files" | grep -v '^$' > "$TMP/own.files.sorted"
  if [ ! -s "$TMP/own.files.sorted" ]; then
    emit_unmeasurable "data-ownership" "$_id" "parse-failed: the declared write-scope location(s) contain no readable files"
    return
  fi

  # A write is a SQL DML/DDL statement naming the entity, or an ORM active-record
  # write on it. Reads are deliberately not matched — a reader is never a violation.
  _wre="(insert[[:space:]]+into|update|delete[[:space:]]+from|create[[:space:]]+table([[:space:]]+if[[:space:]]+not[[:space:]]+exists)?|alter[[:space:]]+table|drop[[:space:]]+table)[[:space:]]+[\"\`']?${_entity}\b"
  _ore="\b${_entity}\.(create|insert|update|save|upsert|destroy|delete|bulkCreate)\("

  _offenders=""; _unattributed=""; _hits=0
  while IFS= read -r _f; do
    if grep -qiE "$_wre" "$_f" 2>/dev/null || grep -qE "$_ore" "$_f" 2>/dev/null; then
      _hits=$((_hits + 1))
      _relf="$(rel "$_f")"
      _mod="$(module_of "$_relf")"
      if [ -z "$_mod" ]; then
        _unattributed="$_unattributed|$_relf"
      else
        case "|$_writers|" in
          *"|$_mod|"*) : ;;
          *) _offenders="$_offenders|$_relf ($_mod)" ;;
        esac
      fi
    fi
  done < "$TMP/own.files.sorted"
  _offenders="${_offenders#|}"; _unattributed="${_unattributed#|}"

  if [ "$_hits" -eq 0 ]; then
    emit_unmeasurable "data-ownership" "$_id" "unsupported-stack: no write to '$_entity' recognised anywhere in the declared scope"
    return
  fi

  _ocount=$(count_items "$_offenders")
  _facts="{\"entity\":\"$(json_escape "$_entity")\",\"ownedBy\":\"$(json_escape "$_owner")\",\"writersAllowed\":$(json_array "$_writers"),\"writeSitesFound\":$_hits,\"foreignWriters\":$(json_array "$_offenders"),\"unattributedWriteSites\":$(json_array "$_unattributed")}"
  if [ "${_ocount:-0}" -gt 0 ]; then
    emit "data-ownership" "$_id" "fail" "$_facts" \
      "$_ocount write site(s) to '$_entity' outside its owning context '$_owner'"
  else
    emit "data-ownership" "$_id" "pass" "$_facts"
  fi
}

cmp_design_token() {
  _id="$1"
  _files="$(get_check "$_id" tokenFiles)"
  _prefix="$(get_check "$_id" prefix)"
  _allowed="$(get_check "$_id" allowed)"

  if [ -z "$_files" ]; then
    emit_unmeasurable "design-token" "$_id" "no-check-declaration: the element names no token file to read"
    return
  fi

  _absent=""; : > "$TMP/tokens"
  for _f in $(printf '%s' "$_files" | tr '|' '\n' | grep -v '^$' | sort); do
    if [ -f "$ROOT/$_f" ]; then
      grep -oE -- '--[A-Za-z0-9_-]+' "$ROOT/$_f" 2>/dev/null >> "$TMP/tokens"
      grep -oE '"[A-Za-z0-9_-]+"[[:space:]]*:' "$ROOT/$_f" 2>/dev/null | sed 's/"[[:space:]]*:$//; s/^"//' >> "$TMP/tokens"
    else
      _absent="$_absent|$_f"
    fi
  done
  _absent="${_absent#|}"

  if [ -n "$_absent" ]; then
    emit "design-token" "$_id" "fail" "{\"missingTokenFiles\":$(json_array "$_absent")}" \
      "artifact-absent: declared token file(s) not present: $(printf '%s' "$_absent" | tr '|' ' ')"
    return
  fi
  sort -u "$TMP/tokens" | grep -v '^$' > "$TMP/tokens.sorted"
  if [ ! -s "$TMP/tokens.sorted" ]; then
    emit_unmeasurable "design-token" "$_id" "parse-failed: no token identifiers could be read from the declared file(s)"
    return
  fi

  _offtaxonomy=""; _missing=""
  if [ -n "$_allowed" ]; then
    while IFS= read -r _t; do
      case "$_prefix" in
        "") : ;;
        *) case "$_t" in "$_prefix"*) : ;; *) continue ;; esac ;;
      esac
      printf '%s' "$_allowed" | tr '|' '\n' | grep -qxF -- "$_t" || _offtaxonomy="$_offtaxonomy|$_t"
    done < "$TMP/tokens.sorted"
    for _a in $(printf '%s' "$_allowed" | tr '|' '\n' | grep -v '^$' | sort); do
      grep -qxF -- "$_a" "$TMP/tokens.sorted" || _missing="$_missing|$_a"
    done
  fi
  _offtaxonomy="${_offtaxonomy#|}"; _missing="${_missing#|}"
  _tokencount=$(wc -l < "$TMP/tokens.sorted" | tr -d ' ')

  _facts="{\"tokensRead\":$_tokencount,\"offTaxonomyTokens\":$(json_array "$_offtaxonomy"),\"missingTokens\":$(json_array "$_missing")}"
  if [ -n "$_offtaxonomy" ] || [ -n "$_missing" ]; then
    emit "design-token" "$_id" "fail" "$_facts" \
      "token set diverges from the declared taxonomy (off-taxonomy: $(printf '%s' "${_offtaxonomy:-none}" | tr '|' ' '); missing: $(printf '%s' "${_missing:-none}" | tr '|' ' '))"
  else
    emit "design-token" "$_id" "pass" "$_facts"
  fi
}

convention_regex() {
  case "$1" in
    camelCase)  printf '^[a-z][A-Za-z0-9]*$' ;;
    PascalCase) printf '^[A-Z][A-Za-z0-9]*$' ;;
    snake_case) printf '^[a-z][a-z0-9_]*$' ;;
    kebab-case) printf '^[a-z][a-z0-9-]*$' ;;
    *) return 1 ;;
  esac
}

# glossary_terms <glossary.md> — the single-word terms in the first column of the
# term table, lowercased. Multi-word terms are skipped on purpose: they cannot appear
# as one identifier word, so matching them would need a phrase model the scan does
# not have, and guessing would produce conflicts nobody can act on.
glossary_terms() {
  awk -F'|' '
    /^[ \t]*\|/ {
      t = $2
      gsub(/^[ \t]+|[ \t]+$/, "", t)
      gsub(/\r/, "", t)
      gsub(/[`*_]/, "", t)
      if (t == "" || t ~ /^-+$/ || tolower(t) == "term") { next }
      if (t ~ /[ \t]/) { next }
      print tolower(t)
    }' "$1" 2>/dev/null
}

cmp_naming_convention() {
  _id="$1"
  _conv="$(get_check "$_id" convention)"
  _applies="$(get_check "$_id" appliesTo)"

  if [ -z "$_conv" ]; then
    emit_unmeasurable "naming-convention" "$_id" "no-check-declaration: the element names no convention to test against"
    return
  fi
  _re="$(convention_regex "$_conv")" || {
    emit_unmeasurable "naming-convention" "$_id" "schema-unrecognised: '$_conv' is not a supported convention (camelCase, PascalCase, snake_case, kebab-case)"
    return
  }
  [ -n "$_applies" ] || _applies="$SRC_DIR"

  _absent=""; : > "$TMP/idents"
  for _p in $(printf '%s' "$_applies" | tr '|' '\n' | grep -v '^$' | sort); do
    if [ -d "$ROOT/$_p" ]; then
      find_files "$ROOT/$_p" | while IFS= read -r _f; do
        grep -oE '(^|[[:space:]])(function|def|const|let|var)[[:space:]]+[A-Za-z_][A-Za-z0-9_]*' "$_f" 2>/dev/null \
          | awk -v file="$(rel "$_f")" '{ print file ":" $NF }'
      done >> "$TMP/idents"
    elif [ -f "$ROOT/$_p" ]; then
      grep -oE '(^|[[:space:]])(function|def|const|let|var)[[:space:]]+[A-Za-z_][A-Za-z0-9_]*' "$ROOT/$_p" 2>/dev/null \
        | awk -v file="$_p" '{ print file ":" $NF }' >> "$TMP/idents"
    else
      _absent="$_absent|$_p"
    fi
  done
  _absent="${_absent#|}"

  if [ -n "$_absent" ]; then
    emit "naming-convention" "$_id" "fail" "{\"missingPaths\":$(json_array "$_absent")}" \
      "artifact-absent: declared scope not present: $(printf '%s' "$_absent" | tr '|' ' ')"
    return
  fi
  sort -u "$TMP/idents" | grep -v '^$' > "$TMP/idents.sorted"
  if [ ! -s "$TMP/idents.sorted" ]; then
    emit_unmeasurable "naming-convention" "$_id" "unsupported-stack: no identifier declarations recognised in the declared scope"
    return
  fi

  _violations=""
  while IFS= read -r _row; do
    _name="${_row##*:}"
    printf '%s' "$_name" | grep -qE "$_re" || _violations="$_violations|$_row"
  done < "$TMP/idents.sorted"
  _violations="${_violations#|}"
  _identcount=$(wc -l < "$TMP/idents.sorted" | tr -d ' ')
  _vcount=$(count_items "$_violations")

  # ── Ubiquitous-language half (C7) — runs ONLY when the element declares both
  #    a context and a glossary root. Without them the facts below are byte-identical
  #    to the pre-C7 output, so an element that never opted in sees no change at all.
  _ctx="$(get_check "$_id" context)"
  _gloss="$(get_check "$_id" glossary)"
  _glossfacts=""; _gcount=0
  if [ -n "$_ctx" ] && [ -n "$_gloss" ]; then
    if [ ! -d "$ROOT/$_gloss" ]; then
      emit "naming-convention" "$_id" "fail" "{\"missingGlossaryRoot\":\"$(json_escape "$_gloss")\"}" \
        "artifact-absent: declared glossary root not present: $_gloss"
      return
    fi
    _ownfile="$ROOT/$_gloss/$_ctx.md"
    if [ ! -f "$_ownfile" ]; then
      # The root resolved but this context has no glossary of its own. Every term
      # would read as foreign, so the language half is NOT measured — and says so
      # rather than emitting a wall of false conflicts.
      _glossfacts=",\"glossaryStatus\":\"own-glossary-absent\",\"glossaryConflicts\":[]"
    else
      glossary_terms "$_ownfile" | sort -u > "$TMP/gloss.own"
      : > "$TMP/gloss.foreign.raw"
      for _gf in $(find "$ROOT/$_gloss" -type f -name '*.md' 2>/dev/null | sort); do
        [ "$_gf" = "$_ownfile" ] && continue
        glossary_terms "$_gf" >> "$TMP/gloss.foreign.raw"
      done
      sort -u "$TMP/gloss.foreign.raw" > "$TMP/gloss.foreign.all"
      comm -23 "$TMP/gloss.foreign.all" "$TMP/gloss.own" > "$TMP/gloss.foreign"

      _conflicts=""
      if [ -s "$TMP/gloss.foreign" ]; then
        while IFS= read -r _row; do
          _iname="${_row##*:}"
          for _w in $(printf '%s' "$_iname" | sed -e 's/\([A-Z]\)/ \1/g' -e 's/[_-]/ /g' | tr 'A-Z' 'a-z'); do
            if grep -qxF "$_w" "$TMP/gloss.foreign" 2>/dev/null; then
              _conflicts="$_conflicts|$_row ($_w)"
              break
            fi
          done
        done < "$TMP/idents.sorted"
      fi
      _conflicts="${_conflicts#|}"
      _gcount=$(count_items "$_conflicts")
      _glossfacts=",\"glossaryStatus\":\"measured\",\"context\":\"$(json_escape "$_ctx")\",\"foreignTermsRead\":$(wc -l < "$TMP/gloss.foreign" | tr -d ' '),\"glossaryConflicts\":$(json_array "$_conflicts")"
    fi
  fi

  _facts="{\"convention\":\"$(json_escape "$_conv")\",\"identifiersRead\":$_identcount,\"violations\":$(json_array "$_violations")$_glossfacts}"
  if [ "${_vcount:-0}" -gt 0 ] && [ "${_gcount:-0}" -gt 0 ]; then
    emit "naming-convention" "$_id" "fail" "$_facts" "$_vcount identifier(s) do not follow $_conv; $_gcount identifier(s) use a term from another context's glossary"
  elif [ "${_vcount:-0}" -gt 0 ]; then
    emit "naming-convention" "$_id" "fail" "$_facts" "$_vcount identifier(s) do not follow $_conv"
  elif [ "${_gcount:-0}" -gt 0 ]; then
    emit "naming-convention" "$_id" "fail" "$_facts" "$_gcount identifier(s) use a term from another context's glossary"
  else
    emit "naming-convention" "$_id" "pass" "$_facts"
  fi
}

cmp_infrastructure() {
  _id="$1"
  _files="$(get_check "$_id" pipelineFiles)"
  _stages="$(get_check "$_id" requiredStages)"

  if [ -z "$_files" ] || [ -z "$_stages" ]; then
    emit_unmeasurable "infrastructure" "$_id" "no-check-declaration: the element names no pipeline file or required stage set"
    return
  fi

  _absent=""; : > "$TMP/pipeline"
  for _f in $(printf '%s' "$_files" | tr '|' '\n' | grep -v '^$' | sort); do
    if [ -f "$ROOT/$_f" ]; then cat "$ROOT/$_f" >> "$TMP/pipeline" 2>/dev/null
    else _absent="$_absent|$_f"; fi
  done
  _absent="${_absent#|}"

  if [ -n "$_absent" ]; then
    emit "infrastructure" "$_id" "fail" "{\"missingPipelineFiles\":$(json_array "$_absent")}" \
      "artifact-absent: declared pipeline file(s) not present: $(printf '%s' "$_absent" | tr '|' ' ')"
    return
  fi

  _missing=""
  for _s in $(printf '%s' "$_stages" | tr '|' '\n' | grep -v '^$' | sort); do
    grep -qiF "$_s" "$TMP/pipeline" 2>/dev/null || _missing="$_missing|$_s"
  done
  _missing="${_missing#|}"
  _declared=$(count_items "$_stages")

  _facts="{\"stagesDeclared\":$_declared,\"missingStages\":$(json_array "$_missing")}"
  if [ -n "$_missing" ]; then
    emit "infrastructure" "$_id" "fail" "$_facts" \
      "pipeline is missing declared stage(s): $(printf '%s' "$_missing" | tr '|' ' ')"
  else
    emit "infrastructure" "$_id" "pass" "$_facts"
  fi
}

cmp_gov_tt_008() {
  _id="$1"
  _registry="$(get_check "$_id" registry)"
  [ -n "$_registry" ] || _registry="contracts/registry.yaml"

  if [ ! -f "$ROOT/$_registry" ]; then
    emit_unmeasurable "GOV-TT-008" "$_id" "set-manifest-absent: no Layer-2 contract registry at $_registry (single-workspace projects have none)"
    return
  fi

  # Registry subset: `- contract: NAME` then `version:`, `compatibilityPolicy:`, `consumerPins: [x, y]`
  awk '
    function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); gsub(/\r/, "", s); gsub(/^["'"'"']|["'"'"']$/, "", s); return s }
    BEGIN { OFS = "\t"; c = "" }
    /^[ \t]*-[ \t]+contract:/ {
      if (c != "") print c, ver, pol, pins
      c = trim(substr($0, index($0, ":") + 1)); ver = ""; pol = ""; pins = ""
      next
    }
    c != "" && /^[ \t]*version:/            { ver = trim(substr($0, index($0, ":") + 1)); next }
    c != "" && /^[ \t]*compatibilityPolicy:/ { pol = trim(substr($0, index($0, ":") + 1)); next }
    c != "" && /^[ \t]*consumerPins:/ {
      v = trim(substr($0, index($0, ":") + 1)); gsub(/^\[|\]$/, "", v); gsub(/[ "'"'"']/, "", v)
      pins = v; next
    }
    END { if (c != "") print c, ver, pol, pins }
  ' "$ROOT/$_registry" 2>/dev/null | sort > "$TMP/registry"

  if [ ! -s "$TMP/registry" ]; then
    emit_unmeasurable "GOV-TT-008" "$_id" "parse-failed: no contract entries could be read from $_registry"
    return
  fi

  _breaches=""; _contracts=0
  while IFS="$(printf '\t')" read -r _c _ver _pol _pins; do
    _contracts=$((_contracts + 1))
    [ -n "$_ver" ] || continue
    case "$_pol" in backward|full) : ;; *) continue ;; esac
    _major="${_ver%%.*}"
    for _p in $(printf '%s' "$_pins" | tr ',' '\n' | grep -v '^$' | sort); do
      _pmajor="${_p%%.*}"
      if [ "${_pmajor:-0}" -lt "${_major:-0}" ] 2>/dev/null; then
        _breaches="$_breaches|$_c published v$_ver under $_pol policy with a consumer pinned to v$_p"
      fi
    done
  done < "$TMP/registry"
  _breaches="${_breaches#|}"
  _bcount=$(count_items "$_breaches")

  _facts="{\"registry\":\"$(json_escape "$_registry")\",\"contractsRead\":$_contracts,\"compatibilityBreaches\":$(json_array "$_breaches")}"
  if [ "${_bcount:-0}" -gt 0 ]; then
    emit "GOV-TT-008" "$_id" "fail" "$_facts" "$_bcount contract(s) breach the declared compatibility policy"
  else
    emit "GOV-TT-008" "$_id" "pass" "$_facts"
  fi
}

# is_iso_date <s> — true when s is exactly YYYY-MM-DD
is_iso_date() {
  printf '%s' "${1:-}" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
}

# str_gt <a> <b> — true when a sorts after b. ISO-8601 dates order lexicographically,
# so this IS a date comparison, and it is identical to the PowerShell sibling's `-gt`
# on the same two strings. No date library is involved in either sibling, which is
# what keeps the two byte-identical across locales and time zones.
str_gt() { awk -v a="${1:-}" -v b="${2:-}" 'BEGIN { exit !(a > b) }'; }

cmp_gov_tt_010() {
  _id="$1"
  _setmanifest="$(get_check "$_id" setManifest)"
  [ -n "$_setmanifest" ] || _setmanifest="workspace-set-manifest.yaml"

  if [ ! -f "$ROOT/$_setmanifest" ]; then
    emit_unmeasurable "GOV-TT-010" "$_id" "set-manifest-absent: no Layer-2 set manifest at $_setmanifest (single-workspace projects have none)"
    return
  fi

  # Record stream: M <mode> <with> <owner> <expiry> | G <team> <receiving> <reviewDate> <owner> <status>
  awk '
    function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); gsub(/\r/, "", s); gsub(/^["'"'"']|["'"'"']$/, "", s); return s }
    function val(l) { return trim(substr(l, index(l, ":") + 1)) }
    function flushm() { if (mw != "") print "M", mmode, mw, mowner, mexp; mw=""; mmode=""; mowner=""; mexp="" }
    function flushg() { if (gt != "") print "G", gt, grecv, grev, gowner, gstat; gt=""; grecv=""; grev=""; gowner=""; gstat="" }
    # Unit separator (0x1F), NOT tab. Tab is IFS *whitespace* in POSIX, so consecutive
    # tabs collapse into one and an empty field silently vanishes — shifting every later
    # field left. That would mis-read exactly the records this comparator exists to catch:
    # the ones with a missing owner or a missing date.
    BEGIN { OFS=sprintf("%c", 31); sec=""; ini=0 }
    /^enablingEngagements:[ \t]*$/ { flushm(); flushg(); sec="eng"; ini=0; next }
    /^members:[ \t]*$/             { flushm(); flushg(); sec="mem"; ini=0; next }
    sec=="mem" && /^[ \t]*-[ \t]+team:/          { flushm(); ini=0; next }
    sec=="mem" && /^[ \t]*interactions:[ \t]*$/  { flushm(); ini=1; next }
    sec=="mem" && ini==1 && /^[ \t]*-[ \t]+with:/ { flushm(); mw=val($0); next }
    sec=="mem" && mw!="" && /^[ \t]*mode:/             { mmode=val($0);  next }
    sec=="mem" && mw!="" && /^[ \t]*modeOwner:/        { mowner=val($0); next }
    sec=="mem" && mw!="" && /^[ \t]*modeExpiry:/       { mexp=val($0);   next }
    sec=="eng" && /^[ \t]*-[ \t]+enablingTeam:/ { flushg(); gt=val($0); next }
    sec=="eng" && gt!="" && /^[ \t]*receivingTeam:/ { grecv=val($0);  next }
    sec=="eng" && gt!="" && /^[ \t]*reviewDate:/    { grev=val($0);   next }
    sec=="eng" && gt!="" && /^[ \t]*owner:/         { gowner=val($0); next }
    sec=="eng" && gt!="" && /^[ \t]*status:/        { gstat=val($0);  next }
    END { flushm(); flushg() }
  ' "$ROOT/$_setmanifest" 2>/dev/null > "$TMP/tt010"

  : > "$TMP/tt010_lapsed"
  : > "$TMP/tt010_incomplete"
  _timeboxed=0
  _openeng=0

  _US="$(printf '\037')"
  while IFS="$_US" read -r _k _a _b _c _d _e; do
    case "$_k" in
      M)
        # Only collaboration/facilitating are time-boxed. x-as-a-service points at a
        # published contract and is meant to be permanent — not a finding.
        case "$_a" in collaboration|facilitating) ;; *) continue ;; esac
        _timeboxed=$((_timeboxed + 1))
        _label="$_a with $_b"
        if [ -z "$_c" ] || [ -z "$_d" ]; then
          _miss=""
          [ -z "$_c" ] && _miss="modeOwner"
          [ -z "$_d" ] && { [ -n "$_miss" ] && _miss="$_miss+modeExpiry" || _miss="modeExpiry"; }
          printf '%s\n' "$_label - missing $_miss" >> "$TMP/tt010_incomplete"
          continue
        fi
        if ! is_iso_date "$_d"; then
          printf '%s\n' "$_label - modeExpiry not a YYYY-MM-DD date: $_d" >> "$TMP/tt010_incomplete"
          continue
        fi
        if str_gt "$AS_OF" "$_d"; then
          printf '%s\n' "$_label - expired $_d, owner $_c" >> "$TMP/tt010_lapsed"
        fi
        ;;
      G)
        [ "$_e" = "open" ] || continue
        _openeng=$((_openeng + 1))
        _label="engagement $_a -> $_b"
        if [ -z "$_d" ] || [ -z "$_c" ]; then
          _miss=""
          [ -z "$_d" ] && _miss="owner"
          [ -z "$_c" ] && { [ -n "$_miss" ] && _miss="$_miss+reviewDate" || _miss="reviewDate"; }
          printf '%s\n' "$_label - missing $_miss" >> "$TMP/tt010_incomplete"
          continue
        fi
        if ! is_iso_date "$_c"; then
          printf '%s\n' "$_label - reviewDate not a YYYY-MM-DD date: $_c" >> "$TMP/tt010_incomplete"
          continue
        fi
        if str_gt "$AS_OF" "$_c"; then
          printf '%s\n' "$_label - review due $_c, owner $_d" >> "$TMP/tt010_lapsed"
        fi
        ;;
    esac
  done < "$TMP/tt010"

  _lapsed="$(sort -u "$TMP/tt010_lapsed" 2>/dev/null | grep -v '^$' | tr '\n' '|' | sed 's/|$//')"
  _incomplete="$(sort -u "$TMP/tt010_incomplete" 2>/dev/null | grep -v '^$' | tr '\n' '|' | sed 's/|$//')"
  _lcount=$(count_items "$_lapsed")
  _icount=$(count_items "$_incomplete")

  _facts="{\"asOf\":\"$(json_escape "$AS_OF")\",\"timeBoxedModes\":$_timeboxed,\"openEngagements\":$_openeng,\"lapsed\":$(json_array "$_lapsed"),\"incomplete\":$(json_array "$_incomplete")}"

  if [ "${_lcount:-0}" -gt 0 ]; then
    emit "GOV-TT-010" "$_id" "fail" "$_facts" "$_lcount time box(es) lapsed as of $AS_OF: $(printf '%s' "$_lapsed" | tr '|' '\n' | sort | tr '\n' '@' | sed 's/@$//' | sed 's/@/ | /g')"
    return
  fi
  if [ "${_icount:-0}" -gt 0 ]; then
    # Never a pass: a mode with no expiry is unbounded, and an unbounded collaboration
    # must not be indistinguishable from a governed one.
    emit_unmeasurable "GOV-TT-010" "$_id" "incomplete-timebox: $(printf '%s' "$_incomplete" | tr '|' '\n' | sort | tr '\n' '@' | sed 's/@$//' | sed 's/@/ | /g')"
    return
  fi
  emit "GOV-TT-010" "$_id" "pass" "$_facts"
}

cmp_gov_tt_009() {
  _id="$1"
  _setmanifest="$(get_check "$_id" setManifest)"
  [ -n "$_setmanifest" ] || _setmanifest="workspace-set-manifest.yaml"

  if [ ! -f "$ROOT/$_setmanifest" ]; then
    emit_unmeasurable "GOV-TT-009" "$_id" "set-manifest-absent: no Layer-2 set manifest at $_setmanifest (single-workspace projects have none)"
    return
  fi

  # Set-manifest subset: `- team: TEAM-X` with `mirrorPath: <dir>`
  awk '
    function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); gsub(/\r/, "", s); gsub(/^["'"'"']|["'"'"']$/, "", s); return s }
    BEGIN { OFS = "\t"; t = "" }
    /^[ \t]*-[ \t]+team:/ { if (t != "" && mp != "") print t, mp; t = trim(substr($0, index($0, ":") + 1)); mp = ""; next }
    t != "" && /^[ \t]*mirrorPath:/ { mp = trim(substr($0, index($0, ":") + 1)); next }
    END { if (t != "" && mp != "") print t, mp }
  ' "$ROOT/$_setmanifest" 2>/dev/null | sort > "$TMP/members"

  if [ ! -s "$TMP/members" ]; then
    emit_unmeasurable "GOV-TT-009" "$_id" "parse-failed: no set members with a mirrorPath could be read from $_setmanifest"
    return
  fi
  _memcount=$(wc -l < "$TMP/members" | tr -d ' ')

  : > "$TMP/xedges"
  while IFS="$(printf '\t')" read -r _team _mp; do
    [ -d "$ROOT/$_mp" ] || continue
    while IFS="$(printf '\t')" read -r _other _omp; do
      [ "$_team" = "$_other" ] && continue
      find_files "$ROOT/$_mp" | while IFS= read -r _f; do
        grep -nE '^[[:space:]]*(import|from|require|using|include|use)[[:space:](]' "$_f" 2>/dev/null \
          | grep -F "$_omp" \
          | while IFS=: read -r _ln _rest; do
              printf '%s imports %s source at %s:%s\n' "$_team" "$_other" "$(rel "$_f")" "$_ln"
            done
      done
    done < "$TMP/members"
  done < "$TMP/members" >> "$TMP/xedges"

  _edges="$(sort -u "$TMP/xedges" 2>/dev/null | grep -v '^$' | tr '\n' '|' | sed 's/|$//')"
  _ecount=$(count_items "$_edges")

  _facts="{\"setManifest\":\"$(json_escape "$_setmanifest")\",\"membersRead\":$_memcount,\"crossWorkspaceImports\":$(json_array "$_edges")}"
  if [ "${_ecount:-0}" -gt 0 ]; then
    emit "GOV-TT-009" "$_id" "fail" "$_facts" "$_ecount cross-workspace source import(s) - members may couple only through published contracts"
  else
    emit "GOV-TT-009" "$_id" "pass" "$_facts"
  fi
}

# ─────────────────────────────────────────────────────────────────────────────
# Dispatch
# ─────────────────────────────────────────────────────────────────────────────

run_element() {
  _id="$1"; _type="$2"
  case "$_type" in
    component-boundary) cmp_component_boundary "$_id" ;;
    technology-choice)  cmp_technology_choice "$_id" ;;
    api-contract)       cmp_api_contract "$_id" ;;
    data-model)         cmp_data_model "$_id" ;;
    data-ownership)     cmp_data_ownership "$_id" ;;
    design-token)       cmp_design_token "$_id" ;;
    naming-convention)  cmp_naming_convention "$_id" ;;
    infrastructure)     cmp_infrastructure "$_id" ;;
    GOV-TT-008)         cmp_gov_tt_008 "$_id" ;;
    GOV-TT-009)         cmp_gov_tt_009 "$_id" ;;
    GOV-TT-010)         cmp_gov_tt_010 "$_id" ;;
    *)                  emit_unmeasurable "$_type" "$_id" "schema-unrecognised: no scripted comparator for type '$_type'" ;;
  esac
}

_emitted=0
while IFS="$(printf '\t')" read -r _rec _id _type _locked _prov; do
  [ "$_rec" = "E" ] || continue
  [ -n "$_type" ] || continue
  is_scripted_type "$_type" || continue
  [ "$ONLY_TYPE" = "all" ] || [ "$ONLY_TYPE" = "$_type" ] || continue
  [ -z "$ONLY_ELEMENT" ] || [ "$ONLY_ELEMENT" = "$_id" ] || continue
  run_element "$_id" "$_type"
  _emitted=$((_emitted + 1))
done < "$TMP/records"

if [ "$_emitted" -eq 0 ]; then
  warn "no scripted governed elements matched the selection (baseline: $BASELINE, type: $ONLY_TYPE)"
fi

exit 0
