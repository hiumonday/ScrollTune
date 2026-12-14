# Scroll transformation benchmark

This is a synthetic source-level comparison of ScrollTune 0.1.0 and [UnnaturalScrollWheels 1.4.2](https://github.com/ther0n/UnnaturalScrollWheels/releases/tag/1.4.2). The pinned source is the commit behind the annotated 1.4.2 tag. Neither app needs to run. The replay never posts events, installs an event tap or touches stored preferences.

From this directory on a Mac with Swift 6 Command Line Tools, run

```sh
./run.sh > replay.txt
python3 size.py /path/to/ScrollTune.app /path/to/UnnaturalScrollWheels.app
```

The shell script downloads and verifies the two upstream source files, extracts the scroll branch of the callback and uses its option defaults without loading UserDefaults. Temporary upstream files and the executable are removed on exit. For both transforms we use an identical loop and the same compiler settings. The upstream code is fetched directly from its GPL-3.0 repository and is never linked into the ScrollTune application.

## Reading the data

- tune uses ScrollTune defaults. uswDefault uses the upstream default fixed step of 3 lines. uswInversionOnly turns off Disable Scroll Acceleration for a direction-only comparison.
- The line inputs are synthetic CGEvents for every nonzero integer from −12 to +12. The half-line set uses the same integer fields, with the fixed-point magnitude reduced by 0.5 and a corresponding point value at 10 points per line. AppKit scrollingDeltaY is checked before and after inversion. A match means the same magnitude and opposite sign. Half-line samples stress field handling and do not estimate frequency on real devices.
- The pixel test uses ±1 through ±12 in pixel units. It checks that all three vertical fields pass through unchanged. The round trip tests whether two inversions restore all three fields in a line event. Changes in point conversion can depend on the machine.
- Timing covers the transform loop on separate fresh integer-line or pixel events, excluding construction, validation, tap delivery, UI and rendering. The execution order cycles through all six permutations of the three modes. There are 6 warmups and 90 measured batches of 2,400 events for each mode and input unit. Each batch reports elapsed nanoseconds divided by 2,400. The p95 is the nearest-rank percentile of batch means, not an individual event percentile.
- Size is the sum of regular file lengths in each extracted bundle. The arm64 estimate omits Intel-only files and counts only the arm64 slice of universal Mach-O files. It is a calculation, not a repackaged working build. Disk allocation, downloads and RAM are different measurements.

The site snapshot and artifact hashes are in [the results file](https://scrolltune.web.app/downloads/scroll-benchmark.txt). Refresh the table and chart when changing the tested build. Never assume a callback microbenchmark predicts perceived latency.
