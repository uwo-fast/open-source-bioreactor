# Run 1: the first tested build

Run 1 is the first build of the reactor that was printed, assembled and run: a 14-day batch of
microalgae on `jar_10L`, inoculated on 2026-12-04. It is the standard `jar_10L_220x305` build with
three settings changed. Everything else is the baseline ([Baseline](../baseline.md)).

## How it departs from the baseline

| setting        | baseline                     | run 1                                                                                                                           | why                                                                          |
| -------------- | ---------------------------- | ------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| impeller D/T   | 1/3, 70 mm                   | 0.45, 94.5 mm, at the standard T/3 positions (70 mm off the floor, 70 mm apart)                                                 | the project supervisor asked for it, because the 70 mm pair looked too small |
| aeration       | 1 vvm, 8.17 L/min, 17.3 SCFH | 0.8 vvm nominal; set by hand between 5 and 17 SCFH, 14-16 SCFH (0.81-0.92 vvm) from 12-06 ([Aeration as run](#aeration-as-run)) | at 1 vvm, bubbles filled the turbidity sampler; raised later as the pH rose  |
| impeller speed | none set                     | 190 rpm in closed loop, under a 200 rpm ceiling                                                                                 | 344 rpm, the Leupold optimum on 70 mm, was visibly too fast                  |

## Where the settings live

The parameter set `jar_10L_run1` in `scad/bioreactor.json` holds the three changes. It is the
`jar_10L_220x305` set plus:

```json
"impeller_bore_ratio": "0.45",
"design_vvm": "0.8",
"run_rpm": "190"
```

They reach `head.scad` this way:

- `impeller_bore_ratio` sets `$impeller_bore_ratio` in `bioreactor.scad`. Every function in
  `head.scad` that sizes the impeller reads it through `head_impeller_bore_ratio()`, so the
  impeller, the sparger, the probe clearances and the print parts all follow it. Clearance and
  spacing stay where the standard puts them in the tank.
- `design_vvm` and `run_rpm` go into the build list `bioreactor.scad` passes to `head()`, as
  `sparge_design_vvm` and `run_rpm`. `head()` reads them through `head_build()`; a build that does
  not set them takes the `head.scad` defaults, 1 vvm and no run point.

To open it, choose `jar_10L_run1` in the Customizer of `scad/bioreactor.scad`. From the command
line, `just render '<filter>' jar_10L_run1` draws it and `just export-parts jar_10L_run1` exports its
parts. What the model reports for it is pinned in `tests/echo/build__jar_10L_run1.txt`.

## What the model reports for it

- **At the run point**, 190 rpm and 0.8 vvm: tip 0.94 m/s, Re 28,200, 1.00 W into 8.17 L =
  122 W/m^3 mean and 10.3 W/kg peak for one impeller, the pair under 0.10 N-m of the motor's
  0.235 N-m rating; blend to 95 % in 5.5 s; kLa 0.0100 1/s coalescing (`drive run`,
  `transfer run`).
- **The turbines set the flow.** They hold their flow pattern against 0.8 vvm down to 172 rpm, so at
  190 rpm they do (`gas at the run point:`). The baseline's 70 mm pair would hold it only above
  283 rpm.
- **The drive cannot reach its no-load speed in this vessel.** At 385 rpm the pair may need up to
  0.41 N-m, over the rating (`WARNING drive:`). On the bench, full drive gave 326 rpm forward and
  337 reverse.
- **Two layout warnings follow from the larger impeller.** The pair is 0.74 D apart, under the
  1-2 D band, and the sparge loop is 0.81 D across, under its 1-2 D band.
- The reactor stands 257.6 mm across and 566.8 mm tall, as the baseline does.

## Aeration as run

The gas rate was set by hand on the rotameter. Nothing logs flow, so this list of operator
readings is the whole record. Each reading was written into a run marker at the time shown (EST).
On 8.17 L, 1 SCFH is 0.058 vvm.

| time             | SCFH | vvm  | what happened                                                                 |
| ---------------- | ---- | ---- | ----------------------------------------------------------------------------- |
| 2026-12-04 17:50 | 17   | 0.98 | air first on                                                                  |
| 2026-12-04 18:12 | 0    | 0    | air off for inoculation                                                       |
| 2026-12-04 20:55 | 17   | 0.98 | air back on after the top-up                                                  |
| 2026-12-04 21:34 | 5    | 0.29 | turned down to test the sampler for bubbles (first recorded as 4, corrected)  |
| 2026-12-04 21:51 | 8    | 0.46 | turned up; the pH was rising at 5                                             |
| 2026-12-05 17:43 | 11   | 0.64 | turned up; the pH had risen from 8.49 to 9.18                                 |
| 2026-12-06 14:20 | 11   | 0.64 | reset; it had drifted to 10                                                   |
| 2026-12-06 14:24 | 14   | 0.81 | turned up; pH about 9.0                                                       |
| 2026-12-06 22:01 | 14   | 0.81 | reset; it had drifted to 13 (13.5 seen at 19:14)                              |
| 2026-12-09 21:40 | 14   | 0.81 | reset; it had drifted to 13                                                   |
| 2026-12-10 19:28 | 17   | 0.98 | switched to building air for a power interruption                             |
| 2026-12-12 00:02 | 14   | 0.81 | building air set to 14 for a second interruption                              |
| 2026-12-12 16:04 | 14   | 0.81 | back to the pump; the building air had drifted to 13                          |
| 2026-12-12 17:17 | 15.5 | 0.90 | turned up; CO2 appeared to limit growth                                       |
| 2026-12-14 10:47 | 16   | 0.92 | turned up                                                                     |
| 2026-12-15 10:42 | 15.5 | 0.90 | turned down; at 16 the sampler reached liquid in only 45 % of overnight reads |

**Between resets the delivered flow is unknown and falling**, by about 1 SCFH every one to three
days: 11 to 10 in under 21 h, 14 to 13 in 7.6 h and again in 72 h, and the building air 14 to 13
overnight. It fell faster in the first days. A time-weighted mean of the set points is therefore an
upper bound, and none is quoted here. The building air entered at the pump outlet, so it passed the
same meter, filter, humidifier and check valve.

**The turbines held the flow pattern at every set point.** With the run's 94.5 mm pair at 190 rpm,
the model at v0.3.1 puts Oldshue's floor at 171.6 rpm at 0.80 vvm, 172.3 at 14 SCFH, 178.2 at
15.5, 180.1 at 16 and 183.8 at 17, so the run speed sat at least 3.4 % above it, the margin at 17 SCFH, and 5.5 % above it at 16. Across
the band the model raises no warning it does not already raise at 0.8 vvm. The sparger's hole
velocity rises from 8.76 to 10.75 m/s, still flagged as beyond its fitted range. The model does not
compute gassed power.

## How the run was set up

- **Cleaning.** The vessel took 0.5 % NaOCl for 30 min, then three rinses in deionised water. The
  bearing and the aluminium condenser coil were left out of the bleach.
- **Probes.** The pH probe was calibrated on 2026-11-02 and the DO probe on 2026-11-09.
- **Culture.** 8.17 L at 23 C, held by the heating pads in a closed loop, heating only. The feed
  pump tops up what the reference samples take and what evaporates.
- **Gas line.** One ReSun 35W, the RMB-51-SSV meter, one `1594522` filter and the 500 mL humidifier
  ([Building it](../build.md#the-gas-line)).
- **Humidifier.** It used about 95-100 mL of water a day, and was refilled on 12-06, 12-09 and
  12-12.
- **Power.** On 12-11 the air pump moved to its own 12 V supply. On the shared rail, the heater
  relay going to full duty while the impeller started sagged the supply, and the impeller's motor
  controller latched a stall fault. Give the air pump its own supply.
- **Pumps.** Two of the three Kamoer pumps ran: the medium feed and the reference sample. The third
  is a spare, to become the harvest line (#192).
- **Controller channels**, from Slice_DCMT `docs/bench/2026-12-01-rig-bring-up.md`:

  | board | motor 1                              | motor 2               |
  | ----- | ------------------------------------ | --------------------- |
  | dcmt0 | impeller, closed-loop speed, encoder | medium feed pump      |
  | dcmt1 | sampler crank                        | reference-sample pump |

  The turbidity head is on port 1, terminal B.
