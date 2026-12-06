/**
 * @file support/ratchet_clamp.scad
 * @brief A ratchet pinch clamp for flexible tubing: a spring loop, two flat jaws, and an arm that
 * latches on a row of teeth
 * @author Cameron K. Brooks
 * @copyright 2026
 *
 * The tube runs through the clamp, across its profile, between a jaw on the base and a jaw on the
 * arm. The arm swings about a C-shaped loop; pressing its end down closes the jaws, and its top
 * catches under one of the teeth on a post at the base's far end. Each tooth holds a gap: the
 * first closes the class's thickest wall, the last its thinnest, where the jaws meet parallel.
 * To release, push the post's tab outward. Thread the tube through before fitting its ends.
 *
 * The clamp is drawn closed, its arm level, and printed with the arm swung open about the loop's
 * centre until the jaws stand clear of the class's largest tube. That treats the loop as a pivot.
 * A printed loop bends rather than pivots, so the teeth land near, not exactly at, their gaps:
 * print one, and adjust from what it does. Rendering reports each tooth's gap and the strain the
 * loop takes, which is reasoned, not cited. Print it lying flat, in PETG or another tough
 * filament: a PLA loop cracks.
 *
 * The class is named from custom/tube_pinch.scad.
 *
 * DATUM: the profile is in x, y, with the base's underside on y = 0 and the loop's centre at
 * x = 0; it is extruded `width` in z.
 */

include <../custom/tube_pinch.scad>;

$fn = $preview ? 48 : 96;

/* [Class] */

// the tube class; this list mirrors custom/tube_pinch.scad
class_name = "5-8.5 mm 1/16 wall"; // [5-8.5 mm 1/16 wall, 8-10 mm 3/32 wall, 12-15 mm 1/16 wall, 12-15 mm 3/32 wall]

/* [Clamp] */

// along the tube
width = 10;
// base and arm thickness
beam = 3;
// spring loop thickness
loop_wall = 1.4;
// the bending strain the loop is sized to, opened as printed; reasoned, not cited, as under
// PETG's yield with room for repeated use
loop_strain = 0.025;
// smallest spring loop inside radius
loop_radius = 4;
// base jaw height above the base
jaw_height = 1;
// between the largest OD and the jaws when open, at the jaws' middle
clearance = 0.5;
// arm length beyond the jaws, to the teeth
reach = 8;
// how far past the thinnest wall's gap the last tooth closes, for a loop that bends short
overtravel = 1;

/* [Latch] */

// how far a tooth reaches over the arm
tooth = 1;
// smallest spacing of the teeth along the arm's path
tooth_pitch = 1.2;
// between the arm's end and the post
post_gap = 0.3;
// post thickness
post = 2.5;

module dummy() {
  // stop the customizer detection from here onwards
}

class = pinch_class_by_name(class_name);
assert(!is_undef(class), str("no tube class is registered as \"", class_name, "\""));

od = pinch_class_od(class);
wall = pinch_class_wall(class);
gap_first = pinch_closed_gap(wall[1]);
gap_last = pinch_closed_gap(wall[0]);

jaw_top = beam + jaw_height;

function rot(p, a) = [p[0] * cos(a) - p[1] * sin(a), p[0] * sin(a) + p[1] * cos(a)];
function polar(p) = atan2(p[1], p[0]);

// For a loop of inside radius r: the pivot at its centre, the arm's underside closed, the jaws
// from beside the loop, and the opening about the pivot that gives gap g at x, with the arm's jaw
// face level at gap_last when closed.
function pivot(r) = [0, beam + r];
function jaws(r) = [r, r + pinch_flat_width(od[1]) + 1];
function opening(x, g, r) =
  let (q = [x, jaw_top + gap_last] - pivot(r)) asin((g + jaw_top - pivot(r)[1]) / norm(q)) - polar(q);
// Printed open until the jaws' middle clears the largest tube, and the arm clears the first tooth.
function print_opening(r) =
  let (j = jaws(r), b = j[1] + reach)
  max(opening((j[0] + j[1]) / 2, od[1] + clearance, r), opening(j[1], 2 * wall[1], r) + asin((beam + tooth + 0.6) / b));
// The inside radius at which that opening bends the loop to loop_strain.
function radius_for(r) =
  max(loop_radius, loop_wall / 2 * print_opening(r) * PI / 180 / (PI * loop_strain) - loop_wall / 2);

ri = radius_for(radius_for(radius_for(loop_radius)));
P = pivot(ri);
arm_under = P[1] + ri;
x0 = jaws(ri)[0];
x1 = jaws(ri)[1];
b = x1 + reach; // the arm's end
printed = print_opening(ri);
strain = loop_wall / 2 * printed * PI / 180 / (PI * (ri + loop_wall / 2));

// A point drawn with the arm closed, with the arm opened by a about the pivot.
function opened(p, a) = P + rot(p - P, a);
// The jaws' gap at x with the arm opened by a.
function gap_at(x, a) = opened([x, jaw_top + gap_last], a)[1] - jaw_top;

// Teeth at the jaws' far edge, the last of the tube to close: from the thickest walls just
// touching, through closing them, to past the thinnest wall's gap by the overtravel.
first = opening(x1, 2 * wall[1], ri);
deepest = opening(x1, max(0.5, gap_last - overtravel), ri);
teeth = max(2, floor(b * (first - deepest) * PI / 180 / tooth_pitch) + 1);
tooth_openings = [for (i = [0:teeth - 1]) first + (deepest - first) * i / (teeth - 1)];
// The strip under the arm clears it, 1 mm, at the deepest tooth.
strip_top = opened([b, arm_under], deepest)[1] - 1;

assert(arm_under > jaw_top + gap_last + 1, "the arm's jaw has no thickness");
assert(gap_at(x0, deepest) > 0, "the deepest tooth closes the jaws' near edges onto each other");
assert(strip_top - beam > 0, "the strip under the arm has no room above the base");

echo(str(
  "ratchet clamp: ", class_name, ", jaws ", x1 - x0, " mm wide, ", gap_at((x0 + x1) / 2, printed), " mm apart open at their middle; ",
  teeth, " teeth, far-edge gaps ", [for (a = tooth_openings) gap_at(x1, a)], " mm, where ", gap_first, " closes the ",
  wall[1], " mm wall and ", gap_last, " the ", wall[0], " mm; printed open ", printed, " deg on a ", ri,
  " mm loop, bending it at about ", strain * 100, " % strain; takes ", pinch_class_covers(class)
));

// The arm, closed: the beam level over the loop, and its jaw down to the closed gap.
module arm_2d() {
  translate([0, arm_under]) square([b, beam]);
  translate([x0, jaw_top + gap_last]) square([x1 - x0, arm_under - jaw_top - gap_last + 0.01]);
}

// The base, its jaw, and a level strip 1 mm under the closed arm out to the post.
module base_2d() {
  square([x1 + 1, beam]);
  translate([x0, beam - 0.01]) square([x1 - x0, jaw_height + 0.01]);
  strip_y = strip_top - beam;
  hull() {
    translate([x1, 0]) square([1, beam]);
    translate([x1, strip_y]) square([1, beam]);
  }
  translate([x1, strip_y]) square([b + post_gap + post / 2 - x1, beam]);
}

// The C-shaped loop, from the base round the back to the arm's root as printed.
module loop_2d() {
  a0 = 90 + printed;
  translate(P)
    intersection() {
      difference() {
        circle(r=ri + loop_wall);
        circle(r=ri);
      }
      polygon([[0, 0], for (a = [a0:5:270]) 2 * (ri + loop_wall) * [cos(a), sin(a)], 2 * (ri + loop_wall) * [0, -1]]);
    }
}

// The post, an arc about the pivot just outside the arm's end, the teeth on its inside and a tab
// at its top to push it off them.
module post_2d() {
  r_in = norm([b + post_gap, arm_under + beam] - P);
  low = polar([b + post_gap, strip_top - beam] - P);
  high = polar(opened([b, arm_under + beam + tooth], first) - P) + 3;
  translate(P) {
    intersection() {
      difference() {
        circle(r=r_in + post);
        circle(r=r_in);
      }
      polygon([[0, 0], for (a = [low:2:high]) 2 * (r_in + post) * [cos(a), sin(a)], 2 * (r_in + post) * [cos(high), sin(high)]]);
    }
    rotate(high) translate([r_in, -post]) square([post + 4, post]);
  }
  for (a = tooth_openings)
    polygon([for (p = [[b - tooth, arm_under + beam], [b + post_gap + 1, arm_under + beam], [b + post_gap + 1, arm_under + beam + 1.5 * tooth]]) opened(p, a)]);
}

linear_extrude(width) {
  base_2d();
  loop_2d();
  post_2d();
  translate(P) rotate(printed) translate(-P) arm_2d();
}
