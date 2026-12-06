#!/usr/bin/env bash
#
# Fail when a printed part is missing from the print manifest.
#
: "${OPENSCAD:=openscad}"
: "${ENTRY:?the justfile exports the list of files that render on their own}"

set -uo pipefail
tmp=$(mktemp -d) && trap 'rm -rf "$tmp"' EXIT
not_printed=(
    render_all                  # the meta flag every other one is measured against
    render_bayonet_lock         # a view of channels the lid buries; the locks print WITH the lid
    render_culture              # the broth at the fill line, which is not a part
    render_motor                # vitamin
    render_motor_mount_inserts  # vitamin, and heat-set into the lid rather than printed
    render_motor_mount_screws   # vitamin
    render_shaft_coupler        # vitamin
    render_bearing              # vitamin
    render_ext_shaft            # vitamin
    render_set_screws           # vitamin
    render_probes               # vitamin - the Atlas bodies in their collets, and the thermocouple
    render_seals                # purchased EPDM: the rim gasket, the plug ring, the port rings
    render_sparge_tubes         # vitamin - the 316 SS riser and support, bought as stock and cut
    render_dose_tubes           # vitamin - the same stock, cut as open dosing tubes
    render_tube_pinlock         # a whole CLASS of port at once; the manifest names each one
    render_probe_pinlock        # through port_to_render, which is what makes them separate
    render_thermocouple_pinlock # parts rather than one STL of five
    render_baffle_pinlock       #
    render_rods                 # vitamin - the M8 studding and its nuts, cut from stock
    render_lights               # vitamin - the LED strips the frame makes room for
    render_stir_fan             # vitamin - the fan, its screws and the magnets in the carrier
    render_stir_bar             # vitamin - the PTFE bar on the punt
    render_heat_pads            # vitamin - the silicone pads the plates hold on the glass
    render_dosing_pumps         # vitamin - the bought pumps, hung on their printed mounts
)
# Query every drive, because each manifest lists only the parts for its own drive and every flag
# must appear in at least one of them. Include the riser, which only the magnetic build on a deep
# jar stands on. Query both baffle designations for the same reason: the cage is only on the list
# for a wall build.
cat > "$tmp/m.scad" <<SCAD
include <$PWD/scad/bioreactor.scad>
_v = reactor_vessel;
for (d = ["shaft", "magnetic", "none", "airlift"]) {
  for (b = ["lid", "wall"], p = head_print_parts(_v, lid_flange_height, d, sparger_name, lid_center_name, condenser_name, b))
    echo(str("PART|", p[2]));
  for (p = frame_print_parts(n_rods, d, riser=true, heat_pad=heat_pads[0])) echo(str("PART|", p[2]));
}
SCAD
"$OPENSCAD" -D render_all=false -o "$tmp/m.csg" "$tmp/m.scad" 2>"$tmp/err" >/dev/null
manifest=$(grep '^ECHO: "PART|' "$tmp/err" | sed 's/^ECHO: "PART|//; s/"$//')
if [ -z "$manifest" ]; then echo "FAIL  could not read the print manifest"; exit 1; fi
failed=0
for f in $(grep -hoE '^render_[a-z_]+' scad/head.scad scad/frame.scad | sort -u); do
    listed=0
    for n in "${not_printed[@]}"; do [ "$n" = "$f" ] && listed=1; done
    if grep -q -- "$f=true" <<< "$manifest"; then
        if [ "$listed" = 1 ]; then
            echo "FAIL  $f  is in the manifest AND listed as not printed - drop it from one"
            failed=1
        fi
    elif [ "$listed" = 0 ]; then
        echo "FAIL  $f  renders something no print manifest row asks for"
        echo "        add it to head_print_parts() or frame_print_parts(), whichever file it is"
        echo "        in, or to not_printed in check-parts if it makes nothing anybody prints"
        failed=1
    fi
done
# Also check that every entry file is accounted for. The two manifests are in head.scad and
# frame.scad, so a printed part in any other entry file reaches no print list. This check makes
# that fail instead of passing silently.
exported=(scad/head.scad scad/frame.scad)
not_exported=(
    scad/bioreactor.scad                        # the whole reactor as a picture, not a part
    scad/custom/gasket_cutter.scad
    scad/custom/impeller.scad
    scad/custom/motor_mount.scad
    scad/custom/sparger.scad                    # exported through the head manifest as
                                                # "sparge_ring", "sparge_arm" or "sparge_loop";
                                                # this file renders only a preview of it
    scad/custom/magnet_hub_cap.scad             # exported through the frame manifest as
                                                # "frame_hub_cap", for the fan the frame selects
    scad/custom/heat_pad_mount.scad             # exported through the frame manifest as
                                                # "heat_pad_plate", when a build names a pad
    scad/custom/peri_pump_frame_mount.scad      # exported through the frame manifest as
                                                # "peri_pump_frame_mount", one per dosing pump
    scad/custom/bearing_blank.scad              # exported through the head manifest as
                                                # "bearing_blank", sized to the lid pocket
    scad/custom/draft_tube.scad                 # exported through the head manifest as
                                                # "draft_tube", sized to the airlift jar
    scad/custom/baffle_cage.scad                # exported through the head manifest as
                                                # "baffle_cage_*", sized to the wall-build jar
    scad/custom/sheet_gasket.scad               # EPDM cut from a sheet with a knife, not printed
    # Bench equipment AROUND the reactor rather than part of it, so on no reactor manifest. Its
    # printed parts are listed in accessory_print_parts() in scad/support/accessories.scad,
    # which `just export-accessories` processes.
    scad/support/bottle_holder.scad             # "bottle_holder" on the accessories list
    scad/support/equipment_cart.scad            # prints NOTHING: bought extrusion, bought
                                                # NopSCADlib brackets, bought castors, and a
                                                # translucent envelope for display only. Never
                                                # built; see dev/future-work.md
    scad/support/electronics_stand.scad         # "stand_corner" on the accessories list; its
                                                # print_corner replaces a bought bracket
    scad/support/estop_box.scad                 # "estop_box_base" and "estop_box_lid" on the
                                                # accessories list
    scad/support/rotameter_stand.scad           # "rotameter_stand" on the accessories list
    scad/support/tube_rack.scad                 # "tube_rack_*" on the accessories list; its
                                                # fit gauge and light sock print on demand
    scad/support/cuvette_holder.scad            # "cuvette_holder" on the accessories list
    scad/support/slide_clamp.scad               # "slide_clamp_*" on the accessories list
    scad/support/ratchet_clamp.scad             # "ratchet_clamp_*" on the accessories list
    scad/custom/peri_pump_head.scad             # a stretch goal rather than part of this build
    scad/custom/gl_port_cap.scad                # the inlet humidifier cap: for a bottle, not the
                                                # reactor, so no reactor manifest includes it
    scad/custom/sampler.scad                    # exported through the head manifest as
                                                # "sampler_base" and "sampler_top" on a lid
                                                # with a sampler port
    scad/custom/sparge_puck.scad                # bench test pieces, one outlet face per print,
                                                # that never go in a jar; see
                                                # analysis/methods/sparge-test-pucks
    scad/custom/condenser_cold_finger.scad      # the split cold finger, printed from its own file
                                                # until head offers it
    scad/custom/condenser_coil.scad             # exported through the head manifest as
                                                # "condenser_coil_<part>" where head places it
    scad/custom/gasket_cutter_v2.scad           # WORK IN PROGRESS: a cutter that uses a
                                                # standard #11 blade rather than a printed edge.
                                                # It renders so it can be previewed during
                                                # development, and is on no print list because
                                                # there is not yet a part to print
)
for f in $ENTRY; do
    seen=0
    for e in "${exported[@]}"; do [ "$e" = "$f" ] && seen=$((seen + 1)); done
    for n in "${not_exported[@]}"; do [ "$n" = "$f" ] && seen=$((seen + 2)); done
    if [ "$seen" = 0 ]; then
        echo "FAIL  $f  renders on its own and reaches no print list"
        echo "        give it a manifest and walk it in export-parts, or say here why not"
        failed=1
    elif [ "$seen" = 3 ]; then
        echo "FAIL  $f  is both walked by export-parts and declared as not walked"
        failed=1
    fi
done

[ $failed -eq 0 ] && echo "ok    every printed part is on the print manifest"
exit $failed
