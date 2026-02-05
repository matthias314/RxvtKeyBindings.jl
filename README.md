# RxvtKeyBindings.jl

This package provides REPL key bindings for the terminal emulator
[rxvt-unicode](https://pod.tst.eu/http://cvs.schmorp.de/rxvt-unicode/doc/rxvt.7.pod).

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
Note that these bindings use the key codes for xterm, not for rxvt.
This setup will work with both terminal emulators because key code translation is only
activated if the user's `TERM` environment variable starts with `"rxvt"`.

```julia
using RxvtKeyBindings: setup_interface

using REPL.LineEdit: COMMAND_GROUP, MIState, refresh_line, edit_shift_move,
    move_line_start, move_line_end, move_input_start, move_input_end

# we need a hack to use `edit_shift_move`, see JuliaLang/julia#60764
for f in (:move_line_start, :move_line_end, :move_input_start, :move_input_end)
    @assert get!(COMMAND_GROUP, f, :movement) === :movement "cannot set command group for $f"
end

const mykeys = Dict{Any,Any}(
    # Home: move to beginning of line
    "\e[H" => "^A",
    # End: move to end of line
    "\e[F" => "^E",
    # Shift-Home: move to beginning of line and activate the region
    "\e[1;2H" => (s::MIState,o...) -> (edit_shift_move(s, move_line_start); refresh_line(s)),
    # Shift-End: move to end of line and activate the region
    "\e[1;2F" => (s::MIState,o...) -> (edit_shift_move(s, move_line_end); refresh_line(s)),
    # Ctrl-Home: move to beginning of input
    "\e[1;5H" => (s::MIState,o...) -> (move_input_start(s); refresh_line(s)),
    # Ctrl-End: move to end of input
    "\e[1;5F" => (s::MIState,o...) -> (move_input_end(s); refresh_line(s)),
    # Ctrl-Shift-Home: move to beginning of input and activate the region
    "\e[1;6H" => (s::MIState,o...) -> (edit_shift_move(s, move_input_start); refresh_line(s)),
    # Ctrl-Shift-End: move to end of input and activate the region
    "\e[1;6F" => (s::MIState,o...) -> (edit_shift_move(s, move_input_end); refresh_line(s)),
)

atreplinit() do repl
    repl.interface = setup_interface(repl; extra_repl_keymap = mykeys)
end
```
