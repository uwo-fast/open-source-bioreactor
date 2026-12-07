// parameters for physical realization of conical centrifuge tubes
// DO NOT FORMAT THIS FILE, as it is manually spaced out for readability

// A conical tube is a cone at the bottom, ending in a small flat tip, on a straight wall that
// tapers slightly wider toward the cap. Brands differ by millimetres in all of it, so each is its
// own row. A value nobody has measured or published is undef, and a part that needs it says so.
//
// body [tip diameter, cone length, OD at the bottom of the straight wall, OD just under the cap,
//       length without the cap]: the cone runs from the tip to where the wall turns straight
// cap  [cap OD, height the closed cap stands above the tube's rim, the cap's own height off the
//       tube]: the cap's skirt reaches down the tube by the difference of the two heights

//                                  ["name",                     part_no, mL, body                             cap]

// VWR conical tubes, measured with calipers on the bench tubes 2026-12-05. The cone length of the
// 50 mL tube was read as about 15 mm, and its angle follows from the tip and the bottom OD. The
// caps' own heights were measured 2026-12-06. The catalog numbers were not recorded.
conical_tube_vwr_15             = ["VWR 15 mL",                 undef,   15, [4,    23.5,  15.9,  16.7,  119.5], [21.6, 1.2,  10.75]];
conical_tube_vwr_50             = ["VWR 50 mL",                 undef,   50, [6,    15,    28.0,  28.8,  115.8], [34.2, 3.45, 12.9 ]];

// Corning Falcon, from Corning's product pages (read 2026-12-05). They give "approximate
// dimensions" only: an OD without saying where it is measured (17 and 30 mm), registered here as
// neither end, and a length that does not say whether the cap is included. Measure a tube before
// building for these.
conical_tube_corning_352096     = ["Corning Falcon 352096",     "352096", 15, [undef, undef, undef, undef, 120 ], [undef, undef, undef]];
conical_tube_corning_352070     = ["Corning Falcon 352070",     "352070", 50, [undef, undef, undef, undef, 115 ], [undef, undef, undef]];

conical_tubes = [conical_tube_vwr_15, conical_tube_vwr_50, conical_tube_corning_352096, conical_tube_corning_352070];

function conical_tube_name(type) = type[0];
function conical_tube_part_number(type) = type[1];
function conical_tube_volume(type) = type[2]; // nominal, mL
function conical_tube_tip(type) = type[3][0];
function conical_tube_cone_length(type) = type[3][1];
function conical_tube_bottom_od(type) = type[3][2];
function conical_tube_top_od(type) = type[3][3];
function conical_tube_length(type) = type[3][4];
function conical_tube_cap_od(type) = type[4][0];
function conical_tube_cap_height(type) = type[4][1]; // above the rim
function conical_tube_cap_length(type) = type[4][2]; // the cap's own height
// How far the closed cap reaches down the outside of the tube, below its rim.
function conical_tube_cap_skirt(type) =
  is_undef(conical_tube_cap_length(type)) || is_undef(conical_tube_cap_height(type)) ? undef
  : conical_tube_cap_length(type) - conical_tube_cap_height(type);

// The cone's half angle, from the tip to the bottom of the straight wall.
function conical_tube_cone_angle(type) =
  atan((conical_tube_bottom_od(type) - conical_tube_tip(type)) / 2 / conical_tube_cone_length(type));

// The tube's OD at height z above its tip: the cone, then the straight wall, taken as tapering
// linearly from the bottom OD to the top OD at the rim.
function conical_tube_od(type, z) =
  let (
    tip = conical_tube_tip(type),
    cone = conical_tube_cone_length(type),
    bottom = conical_tube_bottom_od(type),
    top = conical_tube_top_od(type),
    length = conical_tube_length(type)
  )
  z <= cone ? tip + (bottom - tip) * max(z, 0) / cone
  : bottom + (top - bottom) * (min(z, length) - cone) / (length - cone);

// The body fields a holder needs, by name, for those the row leaves undef.
function conical_tube_missing(type) = [
  for (
    f = [
      ["tip diameter", conical_tube_tip(type)],
      ["cone length", conical_tube_cone_length(type)],
      ["bottom OD", conical_tube_bottom_od(type)],
      ["top OD", conical_tube_top_od(type)],
      ["length", conical_tube_length(type)],
      ["cap OD", conical_tube_cap_od(type)],
    ]
  ) if (is_undef(f[1])) f[0],
];

use <../utils/registries.scad>;
function conical_tube_by_name(name) = registry_by_name(conical_tubes, name, "sSnll");
