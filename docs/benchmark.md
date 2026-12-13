# DibiVodka benchmark

Use the same PC, GPU driver, game build and save for both runs. Compare
DibiVodka to the corresponding upstream VODKA commit with the same graphics
settings first. Test the Radeon preset in a separate run. Record cold startup
and warmed gameplay separately. Keep frame generation off for both.

1. From the source checkout, record Windows memory usage before launching the game with
   `./scripts/measure-memory.ps1 -SystemOnly -Seconds 30 -CsvPath ./windows-before-game.csv`.
   Close unrelated apps beforehand and keep the pagefile system-managed.
2. Load the same save and follow a two-minute city route with identical camera
   and movement. Repeat three times per build. Keep each build's warmed cache.
3. While the game runs, find its process ID with
   `Get-Process vodka | Select-Object Id, Path`. Record the route with
   `./scripts/measure-memory.ps1 -ProcessId 1234 -Seconds 120 -CsvPath ./dibivodka-city.csv`.
   Replace 1234 with the reported process ID. Use a different output path for every run.
4. Record the runtime's average FPS, P99 frame-time readings, cold startup time,
   rendering defects and crashes along with the memory CSV. The CSV includes
   the Windows paging rate, available RAM and the game's private working set
   and private commit. Compare the peak private working set and the minimum
   available RAM across matched runs. The P99 in each runtime log line covers
   that reporting window. It is not a whole-route percentile.
5. Report the hardware, VRAM, system RAM, resolution, upscaler, ray tracing
   mode, scene, commit and whether caches were warm. A lower memory number
   accompanied by lost geometry or worse stalls needs to be reported as a
   trade-off.

[PortWatch VI's scoring description](https://github.com/4lwayz/portwatch-vi/blob/main/index.html)
includes performance, rendering and memory. The
[PortWatch Lab records](https://github.com/4lwayz/portwatch-vi/blob/main/data/community.json)
use a different reference PC. The local route is for matched comparisons.
