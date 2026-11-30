# 038: Key chords

- nexp :: `salotz.038_key-chords`
- long name :: Key chord strings
- executive summary :: Canonical representation for key presses in schemas and documentation.

## Motivation

Desktop catalogs, window managers, Emacs, and game engines all write
chords and all disagree:

- Plasma: `Meta+Ctrl+T` (Meta means the Super key)
- Emacs: `s-C-t` / `C-M-x` (Meta usually means Alt)
- Other UIs: `ctrl+shift+p`, `Win+E`

Without a shared wire form, every catalog invents a regex and every
backend mapping guesses whether `Meta` is Super or Alt.

## Canonical string

```text
Super+Ctrl+T
Ctrl+Alt+Delete
Super+1
F11
```

Rules:

- Tokens are joined by `+` only. No spaces.
- The **last** token is the **key**.
- Every token before the last is a **modifier**.
- Modifiers appear at most once, in this order when present:

  `Super`, `Hyper`, `Ctrl`, `Alt`, `Shift`

- The key is required. `Super` alone is not a chord.
- Letter keys are a single uppercase `A`–`Z`.
- Digit keys are `0`–`9`.
- Other keys use the names in [Keys](#keys).

CUE types: [schemas](schemas/).

## Modifiers

| Token | Meaning |
|-------|---------|
| `Super` | OS/GUI key (Windows key, often macOS Command when treated as Super) |
| `Hyper` | Extra modifier (Emacs `H-`); omit if unused |
| `Ctrl` | Control |
| `Alt` | Alt / Option |
| `Shift` | Shift |

`Meta` is **not** a canonical modifier. See [Aliases](#aliases).

## Keys

- `A`–`Z`
- `0`–`9`
- Function: `F1` … `F24`
- Named: `Return`, `Escape`, `Space`, `Tab`, `Backspace`, `Delete`,
  `Insert`, `Home`, `End`, `PageUp`, `PageDown`, `Left`, `Right`,
  `Up`, `Down`, `Menu`, `Print`, `Pause`, `CapsLock`, `Plus`,
  `Minus`, `Equal`, `Comma`, `Period`, `Slash`, `Semicolon`,
  `Quote`, `Backslash`, `Grave`, `BracketLeft`, `BracketRight`

Do not put raw `+` in the key token (`Plus` is the plus key).

## Aliases (not canonical)

Backends may parse these; they **emit** the canonical token.

| Backend | Super | Ctrl | Alt | Shift |
|---------|-------|------|-----|-------|
| This RFC | `Super` | `Ctrl` | `Alt` | `Shift` |
| Plasma 6 `kglobalshortcutsrc` | `Meta` | `Ctrl` | `Alt` | `Shift` |
| Emacs | `s-` | `C-` | `M-` (usual) | `S-` |
| XKB | `Super_L` / `Super_R` | `Control_L` | `Alt_L` | `Shift_L` |

Plasma **Meta** is Super.
Emacs **M-** is not Super.

Consumers that talk to Plasma translate `Super` → `Meta` at the
backend boundary, not in the catalog.

## Sequences

A **sequence** is two or more chords in order (Emacs `C-c C-x`).
Out of scope.
A catalog that needs sequences should store a list of chords, not a
new string grammar in this RFC.

## Non-goals

- Pointer buttons, scroll, gestures
- Dead keys, compose, AltGr / ISO Level3 as first-class modifiers
- Localization of key names
- A compiler from this string to evdev / XKB keycodes

## Examples

Valid:

```text
T
Ctrl+T
Super+Ctrl+T
Super+Shift+Q
Super+1
Alt+F4
Ctrl+Alt+Delete
```

Invalid:

```text
Super
Meta+1
ctrl+t
Super + T
C-t
Win+E
Ctrl+Super+T
```

(`Ctrl+Super+T` has modifiers out of order. `Meta+1` must be written
`Super+1`.)
