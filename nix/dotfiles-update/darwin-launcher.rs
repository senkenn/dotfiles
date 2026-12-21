use std::process::{exit, Command};

// macOS holds this process, not the update it starts, responsible for the update's App Management
// access, so the update runs as a child instead of replacing this process.
fn main() {
    let status = Command::new("/run/current-system/sw/bin/dotfiles-update")
        .status()
        .unwrap_or_else(|error| {
            eprintln!("dotfiles-update-launcher: {error}");
            exit(1)
        });
    exit(status.code().unwrap_or(1));
}
