#!/usr/bin/env fish
sed -i 's/^# *\(opacity = 0\.9\)/\1/; t; s/^\( *\)opacity = 0\.9/\1# opacity = 0.9/' ~/.config/umbriel/rules.toml
