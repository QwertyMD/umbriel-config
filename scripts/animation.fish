#!/usr/bin/env fish
sed -i 's/^# *\(enabled = false\)/\1/; t; s/^\( *\)enabled = false/\1# enabled = false/' ~/.config/umbriel/animation.toml
