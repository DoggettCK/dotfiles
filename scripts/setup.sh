#!/usr/bin/env bash

SCRIPT_DIR=$(
    # shellcheck disable=2164
    cd "$(dirname "${BASH_SOURCE[0]}")"
    pwd -P
)
DOTFILES_DIR="$SCRIPT_DIR/.."
PACKAGES_DIR="$SCRIPT_DIR/packages"

# shellcheck disable=1091
source "$SCRIPT_DIR/common_functions"

BREW_EXE=
BREWFILE="${PACKAGES_DIR}/Brewfile"

# Locate brew on PATH, falling back to the default install locations.
find_brew() {
    BREW_EXE="$(command -v brew 2>/dev/null || true)"
    if [[ -z "$BREW_EXE" ]]; then
        local candidate
        for candidate in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
            if [[ -x "$candidate" ]]; then
                BREW_EXE="$candidate"
                break
            fi
        done
    fi
}

brew_update() {
    eval "$($BREW_EXE update)"
}

brew_bundle() {
    info_msg "Installing packages via Brew"
    eval "$($BREW_EXE shellenv)"
    brew bundle -v --file "$BREWFILE"
}

update_brew() {
    find_brew
    if [[ -z "$BREW_EXE" ]]; then
        error_msg "Homebrew is required but was not found. Install it from https://brew.sh and re-run."
        exit 1
    fi
    info_msg "Updating Homebrew"
    brew_update
}

stow_everything() {
    info_msg "Symlinking configs via Stow"
    stow_packages "fzf" "kitty" "ghostty" "lazygit" "neovim" "vim" "zsh" "starship"
}

main() {
    pushd "$DOTFILES_DIR" >/dev/null 2>&1 || exit 127

    update_brew

    brew_bundle

    stow_everything

    initialize_submodules

    popd >/dev/null 2>&1 || exit 127
}

main
