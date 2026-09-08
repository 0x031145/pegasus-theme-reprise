# Focus

A gamepad-first Pegasus Frontend theme.

## Testing

`tools/shot` renders the theme offscreen against the real library and writes a
PNG. It copies the tree to a scratch dir before injecting its probe, so a run
never touches the working tree or the live `stats.db`.

    tools/shot --out /tmp/home.png
    tools/shot --tab 1 --out /tmp/library.png
    tools/shot --setup 'root.openSearch()' --out /tmp/search.png
    tools/shot --delay 20000 --out /tmp/ambient.png
    tools/shot --setup 'console.log(api.allGames.count)' --keep

`--keep` prints the scratch path so `run.log` can be read for QML warnings.

`root.openDetail(g)` lays the page out on the next tick, so drive
`detailLoader.item.goTo(n)` from a `Timer` inside `--setup` when probing it.

`--keys "Right Right Up E"` injects presses after setup and logs every sound
that fires as `snd <name>`, so navigation and its audio can be checked without
a screen. Return is only injected where it is consumed: the tab bar, the game
menu, and a page or overlay whose `ownsAccept` is set (the Library chip bar,
the search keyboard). `Hold` presses A
and leaves it down, `Wait` idles one beat and `Release` lets go, so
`--keys "Hold Wait Wait Wait Wait Wait Wait Wait Wait Release"` opens the game
menu; Return is then allowed on any menu item but the first. `Hold:<key>` and
`Release:<key>` do the same for any other probe key, which is how a trigger
burst is reproduced: `--keys "Hold:PgDown Hold:PgDown Release:PgDown"`.

Screenshots are 4K PNGs that take over a second to decode, so probe the
lightbox with `--delay 5000`. Every `--delay`, `--settle` and `--warmup` is QML
time: offscreen has no vsync to pace the animation clock, so it runs near three
times wall time and the numbers read high.

`--gif out.gif` records the run instead of grabbing one frame, and a `.mp4` or
`.webm` name encodes video, which is what keeps cover art out of a GIF palette.
Recording drops the window to the output size — a 1080p grab costs half a
second, capping capture near 2 fps — and holds `--warmup` after setup, because
art decodes on wall time while the QML clock races ahead of it.

## Keys

A launches on release in `theme.qml`: the press starts `holdTimer`, and a hold
past it opens `ui/ContextMenu.qml` beside the page's `menuAnchor` instead. A
page that acts on A itself (a hero button, the search keyboard, the Library
tile) accepts the press, so the release never reaches the shell. Pegasus
repeats a held button as release/press pairs flagged auto-repeat; new handlers
must skip those. L2 and R2 come from an analog axis that Pegasus turns into a
fresh press per sample, so one squeeze is a burst of presses and a single
release: act on the release, as the Library grid does for the collection. A
page may expose `leave()`, which the shell calls when its tab is left or a game
launches; Favourites prunes its hollow cards there and the Library shuts its
open chip list. The shell keeps one focus owner at a time — the page, the tab
bar or the search overlay — in `focusOwner`, and every focus binding hangs off
it, so two of them never race for it.

## Sample game

`tools/sample` builds a stand-in game: it sleeps like a game loading, holds a
fullscreen mpv window, then exits, with no Lutris behind it. `tools/sample run`
starts Pegasus with it registered for that run alone, so ordinary launches
never show it; launch it from there to see the launch flow and splash end to
end. The home rail lists played games once five of them exist, and the sample
has none, so launch it from the Library tab. It lives in its own tree and a
metafile, never in
`pegasus-library` or `game_dirs.txt`: `pegasus-sync` wipes both of anything it
did not write; `tools/shot` reads the live config, so it never sees the game.

## Launch

Launching is a two-process handover: `ui/LaunchOverlay.qml` rises into the
`ui/LaunchFrame.qml` poster and fades it to plain ground before `launch()`,
then Pegasus's `game-start` hook runs `launch/Splash.qml` in a separate `qml`
process that opens on ground and fades the same poster back up. The dip is
deliberate: under GNOME the compositor animates Pegasus's window closing and
the splash's opening, and black on black is the only handover it cannot
expose. The splash's Qt has no QtMultimedia and no wayland plugin, so nothing
it imports may pull those in.

The hook's wrapper and the watcher it detaches both live in `launch/` beside
`Splash.qml`, and resolve `qml`, `xdotool` and `xprop` off PATH.
`tools/install-splash` writes the two hooks into Pegasus's config;
`tools/install-splash print` shows them instead, for a hand install. Only
gamescope will say which window holds the screen, so everywhere else the
watcher holds blind until the `game-end` hook says the game is over.

## Sounds

`sound/Sound.qml` plays one 16-bit WAV per event from `assets/sounds`; call
sites sit in the key handlers, never in `onCurrentIndexChanged`, so
programmatic moves stay silent. `tools/sounds` is the source of truth for the
files: `tools/sounds final` regenerates `assets/sounds` from the picks recorded
in it, `tools/sounds candidates DIR` renders every variant for auditioning.
