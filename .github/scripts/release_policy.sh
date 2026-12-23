#!/bin/bash
# Reusable release policy functions for mostcomm CI

validate_stable_tag() {
    local tag=$1
    if [[ "$tag" =~ ^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]]; then
        return 0
    else
        return 1
    fi
}

validate_publish_context() {
    local ref_type=$1
    local github_ref=$2
    if [[ "$ref_type" == "tag" && "$github_ref" == refs/tags/v* ]]; then
        return 0
    else
        return 1
    fi
}

map_release_mode() {
    local release_mode=$1
    case "$release_mode" in
        release-major) echo "major" ;;
        release-minor) echo "minor" ;;
        release-patch) echo "patch" ;;
        *) return 1 ;;
    esac
}

verify_release_branch() {
    local ref=$1 expected=$2 branch head remote
    case "$ref" in
        refs/heads/main|refs/heads/master) branch=${ref#refs/heads/} ;;
        *) echo "Manual release preparation requires refs/heads/main or refs/heads/master, got $ref" >&2; return 1 ;;
    esac

    head=$(git rev-parse --verify HEAD) || return 1
    if [[ "$head" != "$expected" ]]; then
        echo "Checked-out HEAD $head differs from requested release commit $expected" >&2
        return 1
    fi

    git fetch origin "$ref" || return 1
    remote=$(git rev-parse --verify FETCH_HEAD) || return 1
    if [[ "$remote" != "$expected" ]]; then
        echo "Requested release against $expected but origin/$branch is at $remote" >&2
        return 1
    fi
}
