# Agent instructions

If a required program is unavailable, use the repository's `nix develop` environment when it provides the tool. Otherwise, run it temporarily with `nix shell nixpkgs#<package> --command <command>`.

The user uses `jj` as their primary vcs, so use jj when possible and git as a secondary. They also use `nushell` as their primary shell.

Don't add comments, README text, or other documentation unless asked. The only exception is a comment on code so unusual that a reader can't work out why it must be written that way. Never write a comment to explain a change.

Don't put the user's real setup into code, tests, or docs. That covers ports, hostnames, IPs, paths, and usernames.

Only run Claude models through Claude Code. When you pick a model for another harness or for a delegated task on another provider, never choose a Claude model.
