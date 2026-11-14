#!/usr/bin/env fish
sed -i 's/^# *\(screen = "saturation-boost"\)/\1/; t; s/^\( *\)screen = "saturation-boost"/\1# screen = "saturation-boost"/' ~/.config/umbriel/animation.toml
