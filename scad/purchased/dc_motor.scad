/**
 * @file dc_motor.scad
 * @brief DC motor model, optionally fitted with a gearbox
 * @author Cameron K. Brooks
 * @copyright 2026
 *
 */

use <gearbox.scad>

light_grey = [0.6, 0.6, 0.6];
medium_grey = [0.5, 0.5, 0.5];

function dc_motor_name(type) = type[0];
function dc_motor_part_number(type) = type[9]; // undef where nothing is sold
function dc_motor_diameter(type) = type[1][0]; // diameter of the motor
function dc_motor_length(type) = type[1][1]; // length of the motor
function dc_motor_shaft(type) = type[2]; // [shaft_d, shaft_l] of the bare shaft, optional
function dc_motor_gearbox(type) = type[3]; // gearbox type mounted to the face, optional
function dc_motor_boss(type) = type[4]; // [boss_d, boss_l] raised boss around the shaft exit, optional
function dc_motor_face_screws(type) = type[5]; // [cdist, screw_d] of the motor's own face screws, optional
function dc_motor_output_speeds(type) = type[6]; // [no_load_rpm, rated_rpm] at the output, optional

// Either half can be undef on its own; callers check the half they use.
function dc_motor_no_load_output_rpm(type) = is_undef(type[6]) ? undef : type[6][0];
function dc_motor_rated_output_rpm(type) = is_undef(type[6]) ? undef : type[6][1];

// Torque at which the rated speed is quoted, in N m. The datasheets for this family give kg.cm.
function dc_motor_rated_output_torque(type) = type[7];

function dc_motor_encoder(type) = type[8]; // [ppr, channels, dia, len] of a fitted encoder, optional
// The encoder's body on the back of the motor, [dia, len]; [0, 0] without one.
function dc_motor_encoder_body(type) = let (e = dc_motor_encoder(type)) is_undef(e) ? [0, 0] : [e[2], e[3]];
// Back of the encoder to the gearbox face.
function dc_motor_body_length(type) = dc_motor_length(type) + dc_motor_encoder_body(type)[1];

// Encoder counts per output shaft revolution: every edge on every channel, times the gear ratio.
function dc_motor_encoder_counts_per_output_rev(type) =
  let (e = dc_motor_encoder(type), g = dc_motor_gearbox(type))
    is_undef(e) || is_undef(g) ? undef : e[0] * 2 * e[1] * gearbox_ratio(g);

// Draws the shaft, gearbox and boss when present. The gearbox seats on the motor face and covers
// the shaft. Shaft length is the free length beyond the boss.
module dc_motor(type) {
  diameter = dc_motor_diameter(type);
  length = dc_motor_length(type);
  shaft = dc_motor_shaft(type);
  gearbox_type = dc_motor_gearbox(type);
  boss = dc_motor_boss(type);

  boss_length = is_undef(boss) ? 0 : boss[1];

  union() {
    color(light_grey)
      cylinder(d=diameter, h=length);

    if (dc_motor_encoder_body(type)[1] > 0)
      color(medium_grey)
        translate([0, 0, -dc_motor_encoder_body(type)[1]])
          cylinder(d=dc_motor_encoder_body(type)[0], h=dc_motor_encoder_body(type)[1]);

    if (!is_undef(boss))
      color(light_grey)
        translate([0, 0, length])
          cylinder(d=boss[0], h=boss[1]);

    if (!is_undef(shaft))
      color(medium_grey)
        translate([0, 0, length + boss_length])
          cylinder(d=shaft[0], h=shaft[1]);

    if (!is_undef(gearbox_type))
      translate([0, 0, length])
        gearbox(gearbox_type);
  }
}
