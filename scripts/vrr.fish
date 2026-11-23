#!/usr/bin/env fish
sed -i 's/^# *\(vrr = "always"\)/\1/; t; s/^\( *\)vrr = "always"/\1# vrr = "always"/' ~/.config/umbriel/general.toml
