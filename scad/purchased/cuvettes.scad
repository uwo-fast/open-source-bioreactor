// parameters for physical realization of cuvettes
// DO NOT FORMAT THIS FILE, as it is manually spaced out for readability

// A cuvette is registered by its outside: width and depth across the square body, and height.

//                         ["name",           part_no, [width, depth, height]]

// The standard 10 mm path macro cuvette, 12.5 x 12.5 x 45 mm outside, the size most makers share.
// The holder printed for the bench cuvettes was sized for it and fits them.
cuvette_macro_10mm      = ["macro 10 mm",    undef,   [12.5,  12.5,  45    ]];

cuvettes = [cuvette_macro_10mm];

function cuvette_name(type) = type[0];
function cuvette_part_number(type) = type[1];
function cuvette_width(type) = type[2][0];
function cuvette_depth(type) = type[2][1];
function cuvette_height(type) = type[2][2];

use <../utils/registries.scad>;
function cuvette_by_name(name) = registry_by_name(cuvettes, name, "sSl");
