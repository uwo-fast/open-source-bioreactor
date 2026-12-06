/**
 * @file support/accessories.scad
 * @brief Print list for the bench equipment around one reactor, excluding the reactor itself
 *
 * The reactor's printed parts are head_print_parts() and frame_print_parts(). Bench equipment
 * beside the reactor prints from separate files, each a single part rather than a subassembly, so
 * its list is kept here as [file, name, quantity, flags that render that part alone]. `just
 * export-accessories` reads it.
 *
 * The cart has no printed parts and has not been built; see dev/future-work.md.
 */

function accessory_print_parts() = [
  // one sleeve per dosing pump bottle, at the file default of an 86.1 mm round bottle
  ["scad/support/bottle_holder.scad", "bottle_holder", 3, ""],
  ["scad/support/estop_box.scad", "estop_box_base", 1, "-D part=\"base\""],
  ["scad/support/estop_box.scad", "estop_box_lid", 1, "-D part=\"lid\""],
  // the stand's 3D corner, printed in place of NopSCADlib's bought bracket
  ["scad/support/electronics_stand.scad", "stand_corner", 1, "-D print_corner=true"],
  // holds the gas line's meter upright on the bench
  ["scad/support/rotameter_stand.scad", "rotameter_stand", 1, ""],
  // tube racks for sampling: a block of two 50 mL cells and one of six 15 mL, keyed together. The
  // exporter splits flags on spaces, so the tube is named through its row rather than as a string.
  ["scad/support/tube_rack.scad", "tube_rack_50ml_2x1", 1, "-D tube_name=conical_tube_name(conical_tube_vwr_50) -D columns=2 -D rows=1"],
  ["scad/support/tube_rack.scad", "tube_rack_15ml_3x2", 1, "-D tube_name=conical_tube_name(conical_tube_vwr_15) -D columns=3 -D rows=2"],
  ["scad/support/tube_rack.scad", "tube_rack_key", 2, "-D part=\"key\""],
  // leans a cuvette beside the tube rack, to pipette into it
  ["scad/support/cuvette_holder.scad", "cuvette_holder", 1, ""],
  // tube clamps for the sampler's and the sterile side's 1/16 in wall silicone, one of each kind
  ["scad/support/slide_clamp.scad", "slide_clamp_5-8.5mm", 1, "-D class_name=pinch_class_name(pinch_class_small)"],
  ["scad/support/ratchet_clamp.scad", "ratchet_clamp_5-8.5mm", 1, "-D class_name=pinch_class_name(pinch_class_small)"],
];
