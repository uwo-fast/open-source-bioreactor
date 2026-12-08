# Licensing

This document states which licence covers which parts of this repository, and
explains what that means. [What applies where](#what-applies-where) is the operative
section: it states how these files are made available. The rest of the document is
commentary, provided for convenience. The binding terms are the full texts in
[`LICENSES/`](LICENSES/).

The software and the hardware design files are licensed separately by component.
This is not dual licensing: you do not choose which licence covers a given file.

- **Software** — GNU General Public License v3.0 or later (`GPL-3.0-or-later`) —
  [`LICENSES/GPL-3.0-or-later.txt`](LICENSES/GPL-3.0-or-later.txt)
- **Hardware** — CERN Open Hardware Licence Version 2, Strongly Reciprocal
  (`CERN-OHL-S-2.0`) — [`LICENSES/CERN-OHL-S-2.0.txt`](LICENSES/CERN-OHL-S-2.0.txt)
- **Research data** — Creative Commons Attribution 4.0 International (`CC-BY-4.0`) —
  [`LICENSES/CC-BY-4.0.txt`](LICENSES/CC-BY-4.0.txt)

The root [`LICENSE`](LICENSE) is a copy of the GPL text. GitHub reports only one
licence per repository and reads it from that file, so this document gives the full
picture.

## What applies where

| Path                                                                                        | Licence                                                              |
| ------------------------------------------------------------------------------------------- | -------------------------------------------------------------------- |
| `scad/` — parametric CAD source (`.scad`), except the files listed below                    | `GPL-3.0-or-later` **and** `CERN-OHL-S-2.0`                          |
| `scad/` — the files listed under [GPL-only source](#gpl-only-source)                        | `GPL-3.0-or-later`                                                   |
| Geometry (STL, 3MF) generated from `scad/`, including `printing/`                           | `CERN-OHL-S-2.0`, or `GPL-3.0-or-later` where its source is GPL-only |
| `purchased-parts.csv`, `purchased-parts_1p5L_legacy.csv` — bills of materials               | `CERN-OHL-S-2.0`                                                     |
| `docs/ports_layout.drawio` — drawing                                                        | `CERN-OHL-S-2.0`                                                     |
| `analysis/` — the pipelines, `pyproject.toml` and the READMEs                               | `GPL-3.0-or-later`                                                   |
| `analysis/runs/*/raw/`, `analysis/methods/*/raw/` — measurement data                        | `CC-BY-4.0`                                                          |
| `analysis/runs/*/figures/`, `analysis/methods/*/figures/` — plots of that data              | `CC-BY-4.0`                                                          |
| `scripts/`, `tests/`, `justfile`, `scadman.toml`, `scadman.lock`, `.github/`, other tooling | `GPL-3.0-or-later`                                                   |
| `docs/`, `dev/`, `README.md` and the other root documents                                   | see [Documentation](#documentation)                                  |

Add a row to the table above for each new top-level directory.

Parametric CAD source is granted under both licences so that a licensee who Makes a
Product from the geometry can satisfy CERN-OHL-S-2.0 §4, which requires the Complete
Source: the design in its preferred form for modification, meaning the source, not
the mesh.

### GPL-only source

CERN-OHL-S-2.0 §3.3(d) requires modified source to be licensed as a whole under it,
and GPL-3.0 is not a Compatible Licence (§1.2). A `.scad` file whose source includes
a library licensed only under `GPL-3.0-or-later` therefore cannot also be granted
under CERN-OHL-S-2.0. The files below include one, directly or through another file,
so they and the geometry generated from them are `GPL-3.0-or-later` only. A file added
to `scad/` that includes one of these libraries belongs on this list.

| File                                         | GPL-only library it includes                |
| -------------------------------------------- | ------------------------------------------- |
| `scad/_archive/motor_mount_old.scad`         | bayonet-port-scad                           |
| `scad/_archive/shaftcoupler_test.scad`       | NopSCADlib                                  |
| `scad/_shelf/nopscadlib_m8_rod_and_nut.scad` | NopSCADlib                                  |
| `scad/bioreactor.scad`                       | NopSCADlib, bayonet-port-scad, sampler case |
| `scad/custom/condenser_body.scad`            | bayonet-port-scad                           |
| `scad/custom/condenser_coil.scad`            | bayonet-port-scad                           |
| `scad/custom/condenser_cold_finger.scad`     | bayonet-port-scad                           |
| `scad/custom/gl_port_cap.scad`               | bayonet-port-scad                           |
| `scad/custom/magnet_hub_cap.scad`            | NopSCADlib                                  |
| `scad/custom/sampler.scad`                   | NopSCADlib, bayonet-port-scad, sampler case |
| `scad/custom/sparge_puck.scad`               | NopSCADlib                                  |
| `scad/custom/sparger.scad`                   | NopSCADlib                                  |
| `scad/frame.scad`                            | NopSCADlib                                  |
| `scad/head.scad`                             | NopSCADlib, bayonet-port-scad, sampler case |
| `scad/purchased/fans.scad`                   | NopSCADlib                                  |
| `scad/purchased/magnets.scad`                | NopSCADlib                                  |
| `scad/purchased/set_screws.scad`             | NopSCADlib                                  |
| `scad/purchased/shaft_couplings.scad`        | NopSCADlib                                  |
| `scad/purchased/shafts.scad`                 | NopSCADlib                                  |
| `scad/purchased/thermocouple_probe.scad`     | bayonet-port-scad                           |
| `scad/purchased/thermocouple_probes.scad`    | bayonet-port-scad                           |
| `scad/support/bottle_holder.scad`            | bayonet-port-scad                           |
| `scad/support/electronics_stand.scad`        | NopSCADlib                                  |
| `scad/support/equipment_cart.scad`           | NopSCADlib, bayonet-port-scad, sampler case |
| `scad/utils/bolt_pattern.scad`               | NopSCADlib                                  |

### Documentation

Documentation specific to software is licensed `GPL-3.0-or-later`, and
documentation specific to hardware `CERN-OHL-S-2.0`. A document covering both, and
documentation specific to neither, are licensed under both, at your option.

## Third-party components

Each included component keeps its own licence, which this document does not change.
None of them is vendored. `just setup` fetches each one at the revision pinned in
`scadman.lock`.

| Component                                                                                      | Used through                          | Licence                                 |
| ---------------------------------------------------------------------------------------------- | ------------------------------------- | --------------------------------------- |
| [NopSCADlib](https://github.com/nophead/NopSCADlib)                                            | this repository                       | `GPL-3.0-or-later`                      |
| [bayonet-port-scad](https://github.com/CameronBrooks11/bayonet-port-scad)                      | this repository                       | `GPL-3.0-or-later`                      |
| [bayonet-lock-scad](https://github.com/CameronBrooks11/bayonet-lock-scad)                      | bayonet-port-scad                     | `MIT`                                   |
| [FunctionalOpenSCAD](https://github.com/thehans/FunctionalOpenSCAD)                            | this repository                       | `MIT`                                   |
| [threads-scad](https://github.com/rcolyer/threads-scad)                                        | this repository and bayonet-port-scad | `CC0-1.0`                               |
| [din168-thread-scad](https://github.com/CameronBrooks11/din168-thread-scad)                    | this repository                       | `MIT`                                   |
| [iso4796-bottle-scad](https://github.com/CameronBrooks11/iso4796-bottle-scad)                  | this repository                       | `MIT`                                   |
| [turbidity-sensor](https://github.com/uwo-fast/turbidity-sensor) — `hardware/sampler-case/`    | this repository                       | `GPL-3.0-or-later`                      |
| [turbidity-sensor](https://github.com/uwo-fast/turbidity-sensor) — `hardware/probe/probe.scad` | the sampler case                      | `GPL-3.0-or-later` and `CERN-OHL-S-2.0` |
| [syringe-actuator](https://github.com/uwo-fast/syringe-actuator) — `cad/main.scad`             | the sampler case                      | `GPL-3.0-or-later` and `CERN-OHL-S-2.0` |

## Contributions

"Contribution" means any work of authorship intentionally submitted for inclusion
in this project — a pull request, patch, commit, issue, or other communication —
excluding anything conspicuously marked "Not a Contribution".

Unless you state otherwise, contributions you submit are licensed under whichever
of the licences above covers the files they touch, with no additional terms. By
submitting a contribution you represent that you have the right to license it on
those terms.

## Patents

Both GPL-3.0 (section 11) and CERN-OHL-S-2.0 (section 7) contain express patent
provisions. Review them before using, modifying, or distributing this project.

## Disclaimer of warranty and liability

This section summarises terms in the licences themselves: GPL-3.0 sections 15–17,
CERN-OHL-S-2.0 section 6 and CC-BY-4.0 section 5.

THIS PROJECT, INCLUDING ALL SOFTWARE, HARDWARE DESIGNS AND DATA, IS PROVIDED "AS IS"
WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE
WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE, AND
NON-INFRINGEMENT.

TO THE EXTENT PERMITTED BY APPLICABLE LAW, IN NO EVENT SHALL THE AUTHORS,
CONTRIBUTORS, OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES, OR OTHER
LIABILITY ARISING FROM, OUT OF, OR IN CONNECTION WITH THIS PROJECT.

### Additional disclaimer

The following is not a summary of any of the licences. It is an additional
disclaimer of the kind GPL-3.0 section 7(a) permits, offered alongside them:

HARDWARE DESIGNS HERE HAVE NOT BEEN INDEPENDENTLY VERIFIED OR CERTIFIED FOR SAFETY
OR REGULATORY COMPLIANCE. ANY PHYSICAL PRODUCT MANUFACTURED FROM THEM IS PRODUCED
ENTIRELY AT YOUR OWN RISK. TO THE EXTENT PERMITTED BY APPLICABLE LAW, THE AUTHORS
AND CONTRIBUTORS ARE NOT RESPONSIBLE FOR ANY PERSONAL INJURY, PROPERTY DAMAGE, OR
OTHER HARM RESULTING FROM THE USE OR MANUFACTURE OF PRODUCTS BASED ON THEM.

## Trademarks

None of the licences grants trademark rights. This project does not grant permission
to use the names, trademarks, or logos of the FAST research group or of the
project's contributors, except as needed to describe the project's origin.

## Precedence

Where the commentary in this document and the full licence texts conflict, the full
texts prevail. The scope table above is not commentary. It is the statement of which
files are made available under which terms.
