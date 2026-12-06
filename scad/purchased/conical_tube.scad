/**
 * @file conical_tube.scad
 * @brief A registered conical centrifuge tube, standing on its tip at z = 0, capped
 * @author Cameron K. Brooks
 * @copyright 2026
 *
 * The cap is drawn only where it is registered: from the rim up its registered height, and down
 * its skirt where the skirt is registered.
 */

use <conical_tubes.scad>;

/**
 * @brief Draws a registered conical tube (see conical_tubes.scad)
 * @param type Registered tube
 */
module conical_tube(type) {
  length = conical_tube_length(type);
  color("white", 0.6)
    rotate_extrude($fn=64)
      polygon(
        [
          [0, 0],
          [conical_tube_tip(type) / 2, 0],
          [conical_tube_bottom_od(type) / 2, conical_tube_cone_length(type)],
          [conical_tube_top_od(type) / 2, length],
          [0, length],
        ]
      );
  skirt = is_undef(conical_tube_cap_skirt(type)) ? 0 : conical_tube_cap_skirt(type);
  color("royalblue")
    translate([0, 0, length - skirt])
      cylinder(d=conical_tube_cap_od(type), h=skirt + conical_tube_cap_height(type), $fn=64);
}
