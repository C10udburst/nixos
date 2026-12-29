# Fixes for upstream nixcache-oci lib/cache-builder.sh (rev f192dba).
# Source this AFTER cache-builder.sh; it only redefines functions.
#
# Upstream find_locally_built_paths tests index membership with
# `echo "$own_hashes" | grep -qxF "$h"`. grep -q exits on first match and
# SIGPIPEs the echo (141); under the script's `set -o pipefail` the whole
# condition flips false, so already-indexed paths get re-uploaded every
# run ("echo: write error: Broken pipe" spam). Here-string check: no
# writer to kill, correct exit status.
#
# Never copy cache-builder.sh elsewhere to patch it: it resolves
# proxy/main.py via ${BASH_SOURCE[0]} for its self-substituter, and
# moving the file silently disables cache reuse (rebuilds everything).
# Remove this file once cmspam/nixcache-oci fixes the bug upstream.

find_locally_built_paths() {
    local paths=("$@")

    # Pull our GHCR index so we can skip already-uploaded paths.
    local own_hashes=""
    oci_get_token 2>/dev/null || true
    local existing_manifest
    existing_manifest=$(oci_get_manifest "cache-index" 2>/dev/null)
    if [[ -n "$existing_manifest" ]]; then
        local index_digest
        index_digest=$(echo "$existing_manifest" | jq -r '.layers[0].digest // empty' 2>/dev/null)
        if [[ -n "$index_digest" ]]; then
            own_hashes=$(oci_get_blob "$index_digest" 2>/dev/null | \
                jq -r '.entries | keys[]' 2>/dev/null || true)
        fi
    fi
    local own_count=0
    if [[ -n "$own_hashes" ]]; then
        own_count=$(echo "$own_hashes" | wc -l)
    fi
    info "GHCR index contains $own_count previously-cached entries"

    # Walk the closure once. `nix path-info --json --recursive` returns
    # either a list (newer Nix) or a path-keyed object (older Nix); the
    # jq normalization handles both.
    nix path-info --json --recursive "${paths[@]}" 2>/dev/null | \
        jq -r '
            (if type == "array" then .
             else (to_entries | map({path: .key} + .value))
             end) |
            .[] | select((.signatures // []) | length == 0) | .path
        ' | while IFS= read -r path; do
            [[ -n "$path" ]] || continue
            local h
            h=$(basename "$path" | cut -c1-32)
            if [[ -n "$own_hashes" ]] && grep -qxF "$h" <<<"$own_hashes"; then
                continue
            fi
            echo "$path"
        done | sort -u
}