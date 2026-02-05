# RxvtKeyBindings.jl

This package provides REPL key bindings for the
[rxvt-unicode](https://pod.tst.eu/http://cvs.schmorp.de/rxvt-unicode/doc/rxvt.7.pod)
terminal emulator.

The key bindings in Julia are based on VT220 and xterm keycodes. With this package,
all default key bindings listed in the [manual](https://docs.julialang.org/en/v1/stdlib/REPL/#Key-bindings)
work as well with rxvt.

The package defines the public (non-exported) function `RxvtKeyBindings.setup_interface`,
which serves as a drop-in replacement for `REPL.setup_interface`.
It has the same functionality, but adds key codes used by the rxvt terminal emulator
to the key maps for the standard REPL modes. Rxvt codes for cursor keys, editing keys
and function keys not recognized by Julia are translated to the corresponding xterm
key codes, also with any combination of Shift, Ctrl or Alt. Additionally, rxvt-specific
key bindings are added to the internal keymap `history_prefix_keymap`. Otherwise these
keys would be ignored when browsing the history with cursor up/down or page up/down.

If the environment variable `TERM` is unset or does not start with `"rxvt"`, then no
rxvt key codes are defined.

## Usage

This is analogous to the example in the
[Julia documentation](https://docs.julialang.org/en/v1/stdlib/REPL/#Customizing-keybindings).

### Usage without additional key bindings

The following code, put into the user's `.julia/config/startup.jl` file, sets up the
translation from rxvt to xterm key codes. This applies to cursor keys (Left, Right, Up, Down),
other editing keys (Insert, Delete, Home, End, Page Up, Page Down) and function keys,
without modifier or with any combination of Shift, Alt and Ctrl. (Keep in mind that some
combinations may be captured by the window manager, and Shift-Page Up/Down is rxvt's
default to scroll the line buffer.) In particular, all key combinations involving cursor
keys mentioned in the Julia manual will work as expected. Without this package, this is
only true for cursor keys without modifier and for Ctrl-Left/Right.

```julia
using RxvtKeyBindings: setup_interface

atreplinit() do repl
    repl.interface = setup_interface(repl)
end
```

### Usage with additional key bindings

The following example additionally defines new key bindings.
Note that the bindings below use the key codes for xterm, not for rxvt.
This way the definitions will work with both terminal emulators.
One could instead use rxvt key codes, but that would work with rxvt only.

```julia
using RxvtKeyBindings: setup_interface

const mykeys = Dict{Any,Any}(
    "\e[5;5~" => "\e<",  # Ctrl-PageUp: change to the first history entry
    "\e[6;5~" => "\e>",  # Ctrl-PageDown: change to the last history entry
)

atreplinit() do repl
    repl.interface = setup_interface(repl; extra_repl_keymap = mykeys)
end
```
