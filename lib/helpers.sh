#!/usr/bin/env bash


print_line() {
        local count="${1:-33}"
        local ch="${2:-=}"
        printf '%*s\n' "$count" '' | tr ' ' "$ch"
}

