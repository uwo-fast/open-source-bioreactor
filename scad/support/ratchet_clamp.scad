/**
 * @file support/ratchet_clamp.scad
 * @brief A ratchet pinch clamp for flexible tubing
 * @author Cameron K. Brooks
 * @copyright 2026
 *
 * A spring loop joins a thin base to an arm. A finger under the arm's root presses the tube into
 * a groove between two humps on the base, and the arm's tip latches under the teeth of a hook at
 * the base's far end. The tube runs along the clamp: in through a tunnel in the loop's wall, past
 * the finger, and out through a tunnel that opens downward through the hook.
 *
 * Every dimension below is a named parameter, and the defaults draw the clamp this file was
 * rebuilt from. `size` scales the whole profile evenly, for a bigger or smaller tube; `width` sets
 * the length of tube it closes on. Print it lying on its side, in PETG or another tough filament.
 *
 * DATUM: the profile is in x, y, with the base's underside on y = 0 and the loop's centre at
 * x = 0; it is extruded `width` in z.
 */

$fn = $preview ? 48 : 100;

/* [Size] */

// scales the whole profile evenly
size = 1;
// along the tube
width = 21;

/* [Loop and base] */

// loop outside radius
loop_radius = 9.5;
// loop wall
loop_wall = 1.5;
// base thickness, which grows from where the base is flat to meet the hook's inside
base = 1.5;
base_flat_to = 12;

/* [Pinch] */

// where the humps rise from the base, either side of the groove
hump_start = 0.3;
hump_end = 9.3;
// height of the hump on the loop's side, and on the hook's side
hump_left = 5.9;
hump_right = 5.4;
// the groove between the humps: x of its centre, its radius and the height of its floor
groove_x = 5.2;
groove_radius = 1.55;
groove_floor = 3.86;
// the finger that presses into the groove: width and the height of its round tip
finger_width = 2.9;
finger_tip = 8.5;
// where the finger's root curve meets the inside of the loop, degrees from +x
finger_root_angle = 78;
// height on the finger where that curve starts
finger_root = 12.14;

/* [Arm] */

// level run from the loop's top before the arm rises
arm_flat = 9;
// the arm's tip: x, and the heights of its top and bottom corners
arm_tip_x = 25;
arm_tip_top = 27;
arm_tip_bottom = 25;
// height where the arm's underside meets the finger
arm_under = 12.9;

/* [Hook and teeth] */

// the hook's centre, and its inside and outside radii
hook_x = 25;
hook_y = 8;
hook_inner = 6;
hook_outer = 8;
// top of the post, and its inner and outer x there
post_top = 20;
post_top_x = [29.5, 30];
// the post's outer face bends at this point on its way up from the hook
post_knee = [32, 13];
// the teeth: number, height of the lowest one's underside, spacing, how far each reaches in
// from the post's inner face, and the height of its tip
teeth = 3;
tooth_low = 12;
tooth_pitch = 2.5;
tooth_depth = 1.6;
tooth_tip = 0.5;
// the post's inner face at the lowest tooth, and how far it leans in per mm up
face_x = 30.3;
face_lean = 0.26;

/* [Tube tunnels] */

// through the loop's wall: radius at the outside and at the inside
in_tunnel = [7.16, 6.52];
// out through the hook: start point, angle, and the radius at its start and its end, along a
// length run
out_tunnel_origin = [10.24158, 11.35685];
out_tunnel_angle = -17;
out_tunnel_run = [10, 28];
out_tunnel_radius = [3.0, 8.43];
// tunnels are this much taller than they are wide
tunnel_aspect = 1 / 0.9;

/* [Finish] */

// radius of the profile's corners
edge_round = 0.2;

module dummy() {
  // stop the customizer detection from here onwards
}

L = [0, loop_radius]; // the loop's centre
loop_inner = loop_radius - loop_wall;
finger_x = groove_x + 0.35; // the finger sits just past the groove's centre, as drawn
root_top = L + loop_inner * [cos(finger_root_angle), sin(finger_root_angle)];
finger_left = finger_x - finger_width / 2;
finger_right = finger_x + finger_width / 2;

assert(groove_floor > base, "the groove reaches through the base");
assert(finger_tip > groove_floor, "the finger reaches below the groove's floor");
assert(face_x - tooth_depth > arm_tip_x, "the teeth reach past the arm's tip");

echo(str(
  "ratchet clamp: ", size * (hook_x + hook_outer + loop_radius), " x ", size * max(arm_tip_top, post_top), " x ", width,
  " mm; finger ", size * (finger_tip - groove_floor), " mm over the groove's floor when open, ", teeth, " teeth"
));

// The loop's back half.
module loop_2d() {
  translate(L)
    intersection() {
      difference() {
        circle(r=loop_radius);
        circle(r=loop_inner);
      }
      translate([-loop_radius, -loop_radius]) square([loop_radius, 2 * loop_radius]);
    }
}

// A quarter of an ellipse about c with radii r, from angle a0 to a1.
function quarter(c, r, a0, a1) = [for (i = [0:16]) let (t = a0 + (a1 - a0) * i / 16) c + [r[0] * cos(t), r[1] * sin(t)]];

// The base, thickening toward the hook, and the humps either side of the groove: each flank is a
// quarter ellipse from the base up to the groove's lip.
module base_2d() {
  polygon([[0, 0], [hook_x, 0], [hook_x, hook_y - hook_inner], [base_flat_to, base], [0, base]]);
  gc = [groove_x, groove_floor + groove_radius]; // the groove's centre
  left_lip = groove_x - groove_radius;
  right_end = asin(max(-1, min(1, (hump_right - gc[1]) / groove_radius)));
  right_lip = gc[0] + groove_radius * cos(right_end);
  polygon(
    concat(
      [[hump_start, 0]],
      quarter([hump_start, hump_left], [left_lip - hump_start, hump_left - base], 270, 360),
      [for (i = [0:16]) let (t = 180 + (360 + right_end - 180) * i / 16) gc + groove_radius * [cos(t), sin(t)]],
      quarter([hump_end, hump_right], [hump_end - right_lip, hump_right - base], 180, 270),
      [[hump_end, 0]]
    )
  );
}

// The arm: level off the loop's top, then rising to its tip; its underside runs back down to the
// finger, which hangs into the groove, and its root curves from the finger into the loop.
module arm_2d() {
  polygon(
    [
      [0, 2 * loop_radius], [arm_flat, 2 * loop_radius], [arm_tip_x, arm_tip_top], [arm_tip_x - 0.5, arm_tip_bottom],
      [finger_right + 0.28, arm_under], [finger_right, finger_tip + finger_width / 2], [finger_left, finger_tip + finger_width / 2],
      [finger_left, finger_root], [root_top[0], root_top[1]], [0, 2 * loop_radius - loop_wall],
    ]
  );
  // the finger's round tip
  translate([finger_x, finger_tip + finger_width / 2]) circle(d=finger_width);
}

// The root's face toward the loop: a quarter ellipse from the finger up to the loop.
module root_cut_2d() {
  a = finger_left - root_top[0];
  b = root_top[1] - finger_root;
  translate([root_top[0], finger_root])
    intersection() {
      scale([a, b]) circle(r=1);
      square([a, b]);
    }
}

// The hook at the base's far end, rising into a post with the teeth on its inside. Each tooth has
// a flat underside the arm's tip catches on, a short tip, and a ramp back up to the face.
function face(y) = face_x - face_lean * (y - tooth_low);

module hook_2d() {
  translate([hook_x, hook_y])
    intersection() {
      difference() {
        circle(r=hook_outer);
        circle(r=hook_inner);
      }
      translate([0, -hook_outer]) square([hook_outer, hook_outer]);
    }
  ys = [for (i = [0:teeth - 1]) tooth_low + i * tooth_pitch];
  inner = concat(
    [[hook_x + hook_inner, hook_y]],
    [
      for (i = [0:teeth - 1]) each [
        [face(ys[i]), ys[i]],
        [face(ys[i]) - tooth_depth, ys[i]],
        [face(ys[i]) - tooth_depth, ys[i] + tooth_tip],
        i < teeth - 1 ? [face(ys[i + 1] - tooth_tip), ys[i + 1] - tooth_tip] : post_top_x[0] * [1, 0] + [0, post_top],
      ],
    ]
  );
  polygon(concat(inner, [[post_top_x[1], post_top], post_knee, [hook_x + hook_outer, hook_y]]));
}

module profile_2d() {
  offset(r=edge_round) offset(r=-2 * edge_round) offset(r=edge_round)
    difference() {
      union() {
        loop_2d();
        base_2d();
        arm_2d();
        hook_2d();
      }
      root_cut_2d();
    }
}

// A tunnel along its own x, from run[0] to run[1], its radius r[0] to r[1], taller than wide.
module tunnel(run, r) {
  scale([1, tunnel_aspect, 1])
    rotate([0, 90, 0])
      translate([0, 0, run[0]]) cylinder(h=run[1] - run[0], r1=r[0], r2=r[1]);
}

scale(size) {
  difference() {
    linear_extrude(width / size) profile_2d();
    translate([0, L[1], width / size / 2]) tunnel([-loop_radius - 2.5, -loop_inner + 3], in_tunnel);
    translate([out_tunnel_origin[0], out_tunnel_origin[1], width / size / 2])
      rotate([0, 0, out_tunnel_angle]) tunnel(out_tunnel_run, out_tunnel_radius);
  }
}
