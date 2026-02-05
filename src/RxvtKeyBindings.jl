"""
    $(@__MODULE__)

Provides key bindings for the terminal emulators rxvt and rxvt-unicode.
See `setup_interface` for details.
"""
module RxvtKeyBindings

public setup_interface

using REPL: REPL
using REPL.LineEdit: KeyAlias, PrefixHistoryPrompt, normalize_keys, keymap_merge

const CARET = VERSION < v"1.14-" ? "^$('^'+64)" : "\\^"

const rxvt_keymap = Dict{Any,Any}()

# cursor keys (without modifier as for VT220)
for c in 'A':'D'
    lc = lowercase(c)
    rxvt_keymap["\e[$lc"] = KeyAlias("\e[1;2$c")   # Shift
    rxvt_keymap["\eO$lc"] = KeyAlias("\e[1;5$c")   # Ctrl
    rxvt_keymap["\eO$c"] = KeyAlias("\e[1;6$c")    # Ctrl-Shift
    rxvt_keymap["\e\e[$c"] = KeyAlias("\e[1;3$c")  # Meta
    rxvt_keymap["\e\e[$lc"] = KeyAlias("\e[1;4$c") # Meta-Shift
    rxvt_keymap["\e\eO$lc"] = KeyAlias("\e[1;7$c") # Meta-Ctrl
    rxvt_keymap["\e\eO$c"] = KeyAlias("\e[1;8$c")  # Meta-Ctrl-Shift
end

# Home and End (without modifier as for VT220)
for (i, c) in [(7, 'H'), (8, 'F')]
    rxvt_keymap["\e[$i\$"] = KeyAlias("\e[1;2$c")       # Shift
    rxvt_keymap["\e[$i$CARET"] = KeyAlias("\e[1;5$c")   # Ctrl
    rxvt_keymap["\e[$i@"] = KeyAlias("\e[1;6$c")        # Ctrl-Shift
    rxvt_keymap["\e\e[$i~"] = KeyAlias("\e[1;3$c")      # Meta
    rxvt_keymap["\e\e[$i\$"] = KeyAlias("\e[1;4$c")     # Meta-Shift
    rxvt_keymap["\e\e[$i$CARET"] = KeyAlias("\e[1;7$c") # Meta-Ctrl
    rxvt_keymap["\e\e[$i@"] = KeyAlias("\e[1;8$c")      # Meta-Ctrl-Shift
end

# Insert / Delete / Page Up / Page Down (without modifier as for VT220)
for i in [2, 3, 5, 6]
    rxvt_keymap["\e[$i\$"] = KeyAlias("\e[$i;2~")       # Shift
    rxvt_keymap["\e[$i$CARET"] = KeyAlias("\e[$i;5~")   # Ctrl
    rxvt_keymap["\e[$i@"] = KeyAlias("\e[$i;6~")        # Ctrl-Shift
    rxvt_keymap["\e\e[$i~"] = KeyAlias("\e[$i;3~")      # Meta
    rxvt_keymap["\e\e[$i\$"] = KeyAlias("\e[$i;4~")     # Meta-Shift
    rxvt_keymap["\e\e[$i$CARET"] = KeyAlias("\e[$i;7~") # Meta-Ctrl
    rxvt_keymap["\e\e[$i@"] = KeyAlias("\e[$i;8~")      # Meta-Ctrl-Shift
end

# function keys
## F1 to F4
for i in 1:4
    j = i + 10
    js = i + 22
    c = 'P' + (i-1)
    rxvt_keymap["\e[$j~"] = KeyAlias("\eO$c")             # without modifier
    rxvt_keymap["\e[$js~"] = KeyAlias("\e[1;2$c")         # Shift
    rxvt_keymap["\e[$j$CARET"] = KeyAlias("\e[1;5$c")     # Ctrl
    rxvt_keymap["\e[$js$CARET"] = KeyAlias("\e[1;6$c")    # Ctrl-Shift
    rxvt_keymap["\e\e[$j~"] = KeyAlias("\e[1;3$c")        # Meta
    rxvt_keymap["\e\e[$js~"] = KeyAlias("\e[1;4$c")       # Meta-Shift
    rxvt_keymap["\e\e[$j$CARET"] = KeyAlias("\e[1;7$c")   # Meta-Ctrl
    rxvt_keymap["\e\e[$js$CARET"] = KeyAlias("\e[1;8$c")  # Meta-Ctrl-Shift
end

## F5 to F10 (without modifier as for VT220 and xterm)
for i in 5:10
    j = i + 10 + Int(i > 5) + Int(i > 10)
    js = i + 23 + Int(i > 6)
    rxvt_keymap["\e[$js~"] = KeyAlias("\e[$j;2~")        # Shift
    rxvt_keymap["\e[$j$CARET"] = KeyAlias("\e[$j;5~")    # Ctrl
    rxvt_keymap["\e[$js$CARET"] = KeyAlias("\e[$j;6~")   # Ctrl-Shift
    rxvt_keymap["\e\e[$j~"] = KeyAlias("\e[$j;3~")       # Meta
    rxvt_keymap["\e\e[$js~"] = KeyAlias("\e[$j;4~")      # Meta-Shift
    rxvt_keymap["\e\e[$j$CARET"] = KeyAlias("\e[$j;7~")  # Meta-Ctrl
    rxvt_keymap["\e\e[$js$CARET"] = KeyAlias("\e[$j;8~") # Meta-Ctrl-Shift
end

## F11 and F12 (without modifier as for VT220 and xterm)
for i in 11:12
    j = i + 12
    rxvt_keymap["\e[$j\$"] = KeyAlias("\e[$j;2~")       # Shift
    rxvt_keymap["\e[$j$CARET"] = KeyAlias("\e[$j;5~")   # Ctrl
    rxvt_keymap["\e[$j@"] = KeyAlias("\e[$j;6~")        # Ctrl-Shift
    rxvt_keymap["\e\e[$j~"] = KeyAlias("\e[$j;3~")      # Meta
    rxvt_keymap["\e\e[$j\$"] = KeyAlias("\e[$j;4~")     # Meta-Shift
    rxvt_keymap["\e\e[$j$CARET"] = KeyAlias("\e[$j;7~") # Meta-Ctrl
    rxvt_keymap["\e\e[$j@"] = KeyAlias("\e[$j;8~")      # Meta-Ctrl-Shift
end

const rxvt_prefix_keymap = Dict{Any,Any}(
    "\e\e[*" => "*", # Meta-Arrow, possibly with Shift
    "\e\eO*" => "*", # Meta-Ctrl-Arrow, possibly with Shift
)

# editing commands (without modifier as for VT220) and function keys
for i in 1:34
    i in [9, 10, 16, 22, 27, 30] && continue
    rxvt_prefix_keymap["\e[$i*"] = "*"   # possibly Shift and/or Ctrl
    rxvt_prefix_keymap["\e\e[$i*"] = "*" # Meta and possibly Shift and/or Ctrl
end

"""
    $(@__MODULE__).setup_interface(repl; [hascolor], [extra_repl_keymap])

This function is a drop-in replacement for `REPL.setup_interface`.
It has the same functionality, but adds key codes used by the rxvt terminal emulator
to the key maps for the standard REPL modes. Rxvt codes for cursor keys, editing keys
and function keys not recognized by Julia are translated to the corresponding xterm
key codes, also with any combination of Shift, Ctrl or Alt. Additionally, rxvt-specific
key bindings are added to the internal keymap `history_prefix_keymap`. Otherwise these
keys would be ignored when browsing the history with cursor up/down or page up/down.

If the environment variable `TERM` is unset or does not start with `"rxvt"`, then no
rxvt key codes are defined.
"""
function setup_interface(repl; extra_repl_keymap = repl.options.extra_keymap, kw...)
    if match(r"^rxvt\b", get(ENV, "TERM", "")) === nothing
        REPL.setup_interface(repl; extra_repl_keymap, kw...)
    else
        keymap = if extra_repl_keymap isa Vector
            push!(collect(extra_repl_keymap), rxvt_keymap)
        else
            [extra_repl_keymap, rxvt_keymap]
        end
        interface = REPL.setup_interface(repl; extra_repl_keymap = keymap, kw...)
        i = findfirst(p -> p isa PrefixHistoryPrompt, interface.modes)
        if i !== nothing
            prefix_keymap_dict = interface.modes[i].keymap_dict
            keymap_merge(prefix_keymap_dict, normalize_keys(rxvt_prefix_keymap))
        end
        interface
    end
end

end # module RxvtKeyBindings
