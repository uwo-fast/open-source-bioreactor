/**
 * @file support/cuvette_holder.scad
 * @brief A bench holder that leans a cuvette at 45 deg, to pipette into it from a tube beside it
 * @author Cameron K. Brooks
 * @copyright 2026
 *
 * The cuvette lies in a square pocket tilted at 45 deg, one face on the back of the pocket and its
 * bottom against the front wall, its mouth leaning toward the front. A sample runs down its wall
 * instead of splashing to the bottom. A window through the front wall shows the bottom of the
 * cuvette, and so the level as it fills.
 *
 * The holder stands on a 1 x 2 unit plate (custom/bench_tile.scad), so it keys beside a tube
 * rack. It is drawn as a side profile across its width: a body around the tilted pocket, cut
 * level at the base and the top, with a foot under its back.
 *
 * The defaults reproduce the holder printed for the bench cuvettes, which fits them.
 *
 * DATUM: z = 0 is the underside of the plate; the holder's base is on the plate's top.
 */

include <../purchased/cuvettes.scad>;
use <../custom/bench_tile.scad>;

$fn = $preview ? 48 : 96;

/* [Cuvette] */

// the registered cuvette
cuvette_name = "macro 10 mm"; // [macro 10 mm]

/* [Output] */

// the holder on its plate, the holder alone, or the key that joins plates
part = "holder"; // [holder, bare, key]

/* [Holder] */

// between the cuvette and the pocket, per side
clearance = 0.55;
// beside the pocket, across the holder's width
side_wall = 1.2;
// behind the face the cuvette lies on
back_wall = 1.9;
// in front of the pocket's far side
front_wall = 1.4;
// the wall the cuvette's bottom stands against
end_wall = 2.8;
// height of the holder above its base
height = 19;
// height of the pocket's lowest corner above the base
corner_height = 1.1;
// how far the base reaches behind the foot of the back face
heel = 12.9;
// height of the foot, whose top meets the back face in a notch under the lip
foot_height = 9.7;
// radius of every outside edge of the profile
round = 1.5;

/* [Window] */

// across the holder
window_width = 10;
// along the front wall, to the point of its peaked top
window_length = 10.9;

module dummy() {
  // stop the customizer detection from here onwards
}

cuvette = cuvette_by_name(cuvette_name);
assert(!is_undef(cuvette), str("no cuvette is registered as \"", cuvette_name, "\""));
assert(cuvette_width(cuvette) == cuvette_depth(cuvette), "the pocket is square, for a square cuvette");

s = sqrt(2) / 2;
pocket = cuvette_width(cuvette) + 2 * clearance;
width = pocket + 2 * side_wall;

// The pocket in a frame tilted 45 deg: u runs up its front face and v up its back face. The
// lowest corner, where the two meet, is at y = 0.
function yz(u, v) = [(u - v) * s, (u + v) * s];
u0 = corner_height * s;
v0 = corner_height * s;
u_back = u0 - back_wall; // the outside of the back wall
u_front = u0 + pocket + front_wall;
v_end = v0 - end_wall;

// The back face is y = 2 u_back s - z. Where the profile reaches along y, before rounding:
function back_y(z) = 2 * u_back * s - z;
heel_y = back_y(0) - heel;
lip = back_y(height);
nose = yz(u_front, v_end)[0];
back = min(heel_y, lip);
depth = nose - back;
plate = [1, 2];

assert(foot_height < heel, "the foot stands above where its heel would meet the back face");
assert(width <= bench_tile_size(plate)[0] && depth <= bench_tile_size(plate)[1], "the holder overhangs its plate");
assert(window_width < pocket && window_length < pocket, "the window is wider than the pocket");

echo(str(
  "cuvette holder: ", cuvette_name(cuvette), " leaning 45 deg in a ", pocket, " mm pocket (", clearance,
  " mm a side); ", width, " x ", depth, " x ", height, " mm on a ", plate[0], " x ", plate[1], " unit plate"
));

// The tilted body around the pocket, cut level at the top, and run below the base so the rounding
// leaves the base's edges square.
module body_2d() {
  long = 3 * cuvette_height(cuvette);
  below = 2 * round;
  intersection() {
    union() {
      polygon([yz(u_back, v_end), yz(u_front, v_end), yz(u_front, v_end + long), yz(u_back, v_end + long)]);
      // the foot, from the heel straight up, and level across to the back face
      polygon([[heel_y, -below], [back_y(-below), -below], [back_y(foot_height), foot_height], [heel_y, foot_height]]);
    }
    translate([back - long, -below]) square([2 * long, height + below]);
  }
}

module profile_2d() {
  intersection() {
    offset(r=round) offset(r=-2 * round) offset(r=round) body_2d();
    translate([back - 1, 0]) square([depth + 2, height + 1]);
  }
}

module pocket_2d() {
  long = 3 * cuvette_height(cuvette);
  polygon([yz(u0, v0), yz(u0 + pocket, v0), yz(u0 + pocket, v0 + long), yz(u0, v0 + long)]);
}

// A profile in y, z, extruded across x and centred on it.
module across(w) {
  rotate([90, 0, 90]) linear_extrude(w, center=true) children();
}

// The window, peaked at the top so it prints without a bridge, through the end wall.
module window() {
  centre = u0 + pocket / 2;
  rotate([45, 0, 0])
    translate([0, 0, v_end - 1])
      linear_extrude(end_wall + 1 + 0.01)
        polygon(
          [
            [-window_width / 2, centre - window_length / 2],
            [window_width / 2, centre - window_length / 2],
            [window_width / 2, centre + window_length / 2 - window_width / 2],
            [0, centre + window_length / 2],
            [-window_width / 2, centre + window_length / 2 - window_width / 2],
          ]
        );
}

module holder() {
  difference() {
    across(width) profile_2d();
    across(pocket) pocket_2d();
    window();
  }
}

// Centred on the plate along y, its base on the plate's top.
module on_plate() {
  bench_tile(plate);
  translate([0, -(back + nose) / 2, bench_tile_height()]) holder();
}

if (part == "holder") on_plate();
else if (part == "bare") holder();
else if (part == "key") bench_key();
else assert(false, str("unknown part \"", part, "\""));
