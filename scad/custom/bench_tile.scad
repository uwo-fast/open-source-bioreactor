/**
 * @file bench_tile.scad
 * @brief The base plate that bench holders stand on, on a square grid, and the key that joins two
 * plates edge to edge
 * @author Cameron K. Brooks
 * @copyright 2026
 *
 * A plate covers a whole number of grid units. Every unit edge on its perimeter has a half
 * bow-tie slot, open at the underside, so two plates side by side make one bow-tie pocket and a
 * key in it stops them pulling apart. The slots are under the plate rather than in its top
 * because a holder stands over the edge of a small unit, where a slot from above could not be
 * reached. To join two plates, set a key on the bench and lower both plates over it.
 *
 * A holder stands on the plate's top face, z = bench_tile_height(), and must keep its voids
 * above it there, except a drain at the centre of a unit.
 */

// The grid, the plate and the key, which every plate and key must agree on.
function bench_unit() = 24; // grid pitch
function bench_tile_height() = 6;
function bench_key_height() = 4; // the slot's depth up from the underside
function bench_key_depth() = 5; // how far each half reaches in from the edge
function bench_key_neck() = 5; // width at the edge
function bench_key_head() = 9; // width at its inner end
function bench_key_clearance() = 0.2; // taken off the key on every side

// Width and depth of a plate of [x, y] units.
function bench_tile_size(units) = units * bench_unit();

// One half of the bow-tie, its neck on y = 0 and its head toward +y.
module bench_half_key_2d(grow = 0) {
  polygon(
    [
      [-bench_key_neck() / 2 - grow, -0.01],
      [bench_key_neck() / 2 + grow, -0.01],
      [bench_key_head() / 2 + grow, bench_key_depth() + grow],
      [-bench_key_head() / 2 - grow, bench_key_depth() + grow],
    ]
  );
}

/**
 * @brief The plate, centred on the origin, from z = 0 to bench_tile_height()
 * @param units [x, y] grid units
 * @param corner_radius Radius of the plate's corners
 */
module bench_tile(units = [1, 1], corner_radius = 2) {
  size = bench_tile_size(units);
  u = bench_unit();
  difference() {
    linear_extrude(bench_tile_height())
      offset(r=corner_radius) offset(delta=-corner_radius)
          square(size, center=true);
    // A slot at the middle of every unit edge, entering the plate from its edge.
    for (i = [0:units[0] - 1], s = [-1, 1])
      translate([(i + 0.5) * u - size[0] / 2, s * size[1] / 2, -0.01])
        rotate([0, 0, s > 0 ? 180 : 0])
          linear_extrude(bench_key_height() + 0.01) bench_half_key_2d();
    for (j = [0:units[1] - 1], s = [-1, 1])
      translate([s * size[0] / 2, (j + 0.5) * u - size[1] / 2, -0.01])
        rotate([0, 0, s > 0 ? 90 : -90])
          linear_extrude(bench_key_height() + 0.01) bench_half_key_2d();
  }
}

/**
 * @brief The key that joins two plates, lying flat as it prints and as it sits in the slots
 */
module bench_key() {
  linear_extrude(bench_key_height() - bench_key_clearance())
    offset(delta=-bench_key_clearance()) {
      bench_half_key_2d();
      mirror([0, 1, 0]) bench_half_key_2d();
    }
}
