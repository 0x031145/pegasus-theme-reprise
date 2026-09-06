# Focus

A gamepad-first Pegasus Frontend theme.

## Testing

`tools/shot` renders the theme offscreen against the real library and writes a
PNG. It copies the tree to a scratch dir before injecting its probe, so a run
never touches the working tree or the live `stats.db`.

    tools/shot --out /tmp/home.png
    tools/shot --tab 1 --out /tmp/library.png
    tools/shot --delay 20000 --out /tmp/ambient.png
    tools/shot --setup 'console.log(api.allGames.count)' --keep

`--keep` prints the scratch path so `run.log` can be read for QML warnings.

`root.openDetail(g)` lays the page out on the next tick, so drive
`detailLoader.item.goTo(n)` from a `Timer` inside `--setup` when probing it.

`--keys "Right Right Up E"` injects presses after setup and logs every sound
that fires as `snd <name>`, so navigation and its audio can be checked without
a screen. Return is only injected where a page consumes it. `Hold` presses A
and leaves it down, `Wait` idles one beat and `Release` lets go, so
`--keys "Hold Wait Wait Wait Wait Wait Wait Wait Wait Release"` opens the game
menu; Return is then allowed on any menu item but the first.

Screenshots are 4K PNGs that take over a second to decode, so probe the
lightbox with `--delay 5000`.

## Keys

A launches on release in `theme.qml`: the press starts `holdTimer`, and a hold
past it opens `ui/ContextMenu.qml` beside the page's `menuAnchor` instead. A
page that acts on A itself (a hero button, the search keyboard, the Library
tile) accepts the press, so the release never reaches the shell. Pegasus
repeats a held button as release/press pairs flagged auto-repeat; new handlers
must skip those. A page may expose `leave()`, which the shell calls when its
tab is left or a game launches; Favourites prunes its hollow cards there.

## Sample game

`tools/sample` installs a stand-in game into the real library: it sleeps like
a game loading, holds a fullscreen mpv window, then exits, with no Lutris
behind it. Launch it from Pegasus to see the launch flow and splash end to
end. The home rail only lists played games, so the first run starts from the
Library tab.

## Sounds

`core/Sound.qml` plays one 16-bit WAV per event from `assets/sounds`; call
sites sit in the key handlers, never in `onCurrentIndexChanged`, so
programmatic moves stay silent. `tools/sounds` is the source of truth for the
files: `tools/sounds final` regenerates `assets/sounds` from the picks recorded
in it, `tools/sounds candidates DIR` renders every variant for auditioning.
