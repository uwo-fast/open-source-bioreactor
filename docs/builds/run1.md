# Run 1: the first tested build

Run 1 is the first build of the reactor that was printed, assembled and run: a 14-day batch of
microalgae on `jar_10L`, inoculated on 2026-12-04. It is the standard `jar_10L_220x305` build with
three settings changed. Everything else is the baseline ([Baseline](../baseline.md)).

## How it departs from the baseline

| setting        | baseline                     | run 1                                                                           | why                                                                          |
| -------------- | ---------------------------- | ------------------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| impeller D/T   | 1/3, 70 mm                   | 0.45, 94.5 mm, at the standard T/3 positions (70 mm off the floor, 70 mm apart) | the project supervisor asked for it, because the 70 mm pair looked too small |
| aeration       | 1 vvm, 8.17 L/min, 17.3 SCFH | 0.8 vvm, 6.54 L/min, 13.85 SCFH                                                 | at 1 vvm, bubbles filled the turbidity sampler                               |
| impeller speed | none set                     | 190 rpm in closed loop, under a 200 rpm ceiling                                 | 344 rpm, the Leupold optimum on 70 mm, was visibly too fast                  |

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

## How the run was set up

- **Cleaning.** The vessel took 0.5 % NaOCl for 30 min, then three rinses in deionised water. The
  bearing and the aluminium condenser coil were left out of the bleach.
- **Probes.** The pH probe was calibrated on 2026-11-02 and the DO probe on 2026-11-09.
- **Culture.** 8.17 L at 23 C, held by the heating pads in a closed loop, heating only. The feed
  pump tops up what the reference samples take and what evaporates.
- **Gas line.** One ReSun 35W, the RMB-51-SSV meter, one `1594522` filter and the 500 mL humidifier
  ([Building it](../build.md#the-gas-line)).
- **Pumps.** Two of the three Kamoer pumps ran: the medium feed and the reference sample. The third
  is a spare, to become the harvest line (#192).
- **Controller channels**, from Slice_DCMT `docs/bench/2026-12-01-rig-bring-up.md`:

  | board | motor 1                              | motor 2               |
  | ----- | ------------------------------------ | --------------------- |
  | dcmt0 | impeller, closed-loop speed, encoder | medium feed pump      |
  | dcmt1 | sampler crank                        | reference-sample pump |

  The turbidity head is on port 1, terminal B.
