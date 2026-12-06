/**
 * @file tube_pinch.scad
 * @brief Size classes for printed tube clamps, and the gap that closes a tube
 * @author Cameron K. Brooks
 * @copyright 2026
 *
 * A clamp closes a flexible tube by squeezing its two walls together. One clamp covers a class of
 * tubes: a range of outside diameters to take in, and a range of walls to close. The clamp must
 * open past the largest outside diameter, and close the thinnest wall, which needs the smallest
 * gap; the thickest wall is squeezed hardest.
 *
 * Flattened, a tube is half its circumference wide, so a jaw or slot that closes it must be at
 * least that long across it.
 */

// The tubes this build clamps, from the rows of purchased-parts.csv that name them: [name, OD,
// wall], mm. Where the list allows two walls, both are here.
function pinch_line_tubes() = [
  ["sampler silicone 1/8 x 1/4 in", 6.35, 1.5875],
  ["sterile silicone 3/16 in, 1/16 in wall", 7.9375, 1.5875],
  ["sterile silicone 3/16 in, 3/32 in wall", 9.525, 2.38125],
  ["air line 3/8 in, 1/16 in wall", 12.7, 1.5875],
  ["air line 3/8 in, 3/32 in wall", 14.2875, 2.38125],
];

// Each class keeps its walls within 1/16 in or 3/32 in, so a fixed gap that closes the thinnest
// does not crush the thickest.
//                          ["name",               [OD min, OD max], [wall min, wall max]]
pinch_class_small        = ["5-8.5 mm 1/16 wall", [5,      8.5   ], [1.5,      1.7      ]];
pinch_class_small_thick  = ["8-10 mm 3/32 wall",  [8,      10    ], [2.2,      2.5      ]];
pinch_class_large        = ["12-15 mm 1/16 wall", [12,     15    ], [1.5,      1.7      ]];
pinch_class_large_thick  = ["12-15 mm 3/32 wall", [12,     15    ], [2.2,      2.5      ]];

pinch_classes = [pinch_class_small, pinch_class_small_thick, pinch_class_large, pinch_class_large_thick];

function pinch_class_name(type) = type[0];
function pinch_class_od(type) = type[1]; // [min, max]
function pinch_class_wall(type) = type[2]; // [min, max]

use <../utils/registries.scad>;
function pinch_class_by_name(name) = registry_by_name(pinch_classes, name, "sll");

// A tube is taken as closed when its two walls are squeezed to this fraction of their thickness.
// Reasoned, not cited: walls squeezed only to touch can leave the lumen's edges open.
function pinch_squeeze() = 0.8;

// The gap that closes a tube of this wall.
function pinch_closed_gap(wall) = 2 * wall * pinch_squeeze();

// The width of a tube of this OD, flattened.
function pinch_flat_width(od) = PI * od / 2;

// The line's tubes a class takes in and closes, by name.
function pinch_class_covers(type) = [
  for (t = pinch_line_tubes())
    if (
      t[1] >= pinch_class_od(type)[0] && t[1] <= pinch_class_od(type)[1]
      && t[2] >= pinch_class_wall(type)[0] && t[2] <= pinch_class_wall(type)[1]
    ) t[0],
];
