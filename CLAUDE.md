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
