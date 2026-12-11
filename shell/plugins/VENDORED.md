# Vendored plugins

Third-party plugins copied into this fork at a pinned upstream commit. Their IDs
are deliberately left at the original vendor prefix: `~/.config/omarchy/shell.json`
addresses bar widgets by ID, and renaming one to `omarchy.*` would drop it from
the bar.

| ID | Upstream | Pinned commit | Licence |
|----|----------|---------------|---------|
| `huacnlee.which-key` | https://github.com/huacnlee/omarchy-which-key | `fba0cdb472c90eb5a4e8bb5113030d087024a805` | MIT |
| `io.github.thetrueferret.decent-workspaces` | https://github.com/TheTrueFerret/omarchy-decent-workspaces | `926bf523c4c103b8d7c5e5b42fb426ad260cff22` | MIT |
| `modib.activity-monitor` | https://github.com/modib/omarchy-activity-monitor | `4046597b9fa8e2514e64c24c7a447f7609705d9c` | MIT |
| `nagualcode.touchflow` | https://github.com/nagualcode/omarchy-touchflow | `cae6c50dc1ec2d22600249a7adbb1eb2fdcf8f9c` | MIT |

`ruan.cpu-boost` is first-party to this fork, not vendored. It needs
`/etc/tmpfiles.d/cpu-boost.conf` to grant `wheel` the cpufreq knob — a fixed
system path that `omarchy dev link` does not cover, so it has to be installed
separately.

## Updating one

    git -C /tmp clone <upstream> p && rsync -a --exclude=.git /tmp/p/ shell/plugins/<id>/

Then update the pinned commit above and commit. Nothing pulls these
automatically; each bump is a deliberate act.
