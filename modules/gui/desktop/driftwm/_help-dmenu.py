#!/usr/bin/env python3
"""driftwm keybinding help menu.

Lists the effective bindings (built-in defaults merged with the config,
including hot reloads) via `driftwm msg --json bindings`, lets the user pick
one with rofi (noctalia dmenu shim) and re-runs it via `driftwm msg action`.
"""

import json
import re
import subprocess
import sys

KEY_MAP = {
    # Modifiers
    "mod": "⌘",
    "super": "⌘",
    "win": "⌘",
    "shift": "⇧",
    "alt": "⎇",
    "ctrl": "⌃",
    "control": "⌃",
    # Special keys
    "enter": "⏎",
    "return": "⏎",
    "space": "␣",
    "backspace": "⌫",
    "tab": "⇥",
    "escape": "⎋",
    "esc": "⎋",
    "print": "⎙",
    # Punctuation & Math
    "period": ".",
    "comma": ",",
    "plus": "+",
    "minus": "-",
    "equal": "=",
    "equals": "=",
    "slash": "/",
    "backslash": "\\",
    "semicolon": ";",
    "apostrophe": "'",
    # Arrows
    "up": "↑",
    "down": "↓",
    "left": "←",
    "right": "→",
}

MODIFIERS = {"mod", "super", "win", "shift", "alt", "ctrl", "control"}

# Only keyboard bindings are listed; taps, mouse, gestures and touch are skipped.
SECTIONS = [
    ("keys", None, True),
]


def camel_case(name: str) -> str:
    """XF86AudioRaiseVolume -> Audio Raise Volume."""
    name = name.replace("XF86", "")
    return re.sub(r"(?<=[a-z])(?=[A-Z])", " ", name)


def prettify_trigger(trigger: str, keyboard: bool) -> str:
    """Maps modifier and key names to glyphs; button/gesture words stay literal."""
    parts = []
    for part in trigger.split("+"):
        lower = part.lower()
        if part.startswith("XF86"):
            parts.append(camel_case(part))
        elif lower in KEY_MAP and (keyboard or lower in MODIFIERS):
            parts.append(KEY_MAP[lower])
        else:
            parts.append(part)
    return " ".join(parts)


def shorten_action(action: str) -> str:
    """Renders absolute paths (exec/spawn targets) as their basename."""

    def repl(m: re.Match) -> str:
        name = m.group(0).rstrip("/").split("/")[-1]
        # strip the 32-char nix hash prefix from store basenames
        return re.sub(r"^[0-9a-z]{32}-", "", name)

    return re.sub(r"(?<!\S)/\S*", repl, action)


def load_bindings() -> dict:
    try:
        proc = subprocess.run(
            ["driftwm", "msg", "--json", "bindings"],
            capture_output=True,
            text=True,
            check=True,
        )
    except FileNotFoundError:
        sys.exit("Error: 'driftwm' not found in PATH.")
    except subprocess.CalledProcessError as e:
        sys.exit(f"Error running 'driftwm msg --json bindings': {(e.stderr or '').strip() or e}")

    try:
        reply = json.loads(proc.stdout)
    except json.JSONDecodeError as e:
        sys.exit(f"Error parsing bindings JSON: {e}")

    if "Ok" not in reply:
        sys.exit(f"driftwm returned an error: {reply.get('Err', reply)}")
    return reply["Ok"]["Bindings"]


def build_menu(bindings: dict) -> dict:
    """Maps the pretty menu line -> the action to re-run."""
    menu = {}
    for field, prefix, keyboard in SECTIONS:
        for binding in bindings.get(field, []):
            trigger = prettify_trigger(binding["trigger"], keyboard)
            context = binding.get("context")
            ctx = f" [{context}]" if context else ""
            label = f"{prefix} " if prefix else ""
            action = binding["action"]
            line = f"{label}{trigger}{ctx}  │  {shorten_action(action)}"
            menu[line] = action
    return menu


def main():
    menu = build_menu(load_bindings())
    if not menu:
        sys.exit("No bindings found.")

    rofi_input = "\n".join(menu.keys())
    try:
        rofi_proc = subprocess.run(
            ["rofi", "-dmenu", "-p", "⌨ Keybindings", "-i"],
            input=rofi_input,
            capture_output=True,
            text=True,
            check=True,
        )
        selected = rofi_proc.stdout.strip()
    except subprocess.CalledProcessError:
        # Exit smoothly if the user presses Escape or closes the menu
        sys.exit(0)

    if selected in menu:
        subprocess.Popen(["driftwm", "msg", "action", menu[selected]])


if __name__ == "__main__":
    main()