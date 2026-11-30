// parameters for physical realization of gas flow meters
// DO NOT FORMAT THIS FILE, as it is manually spaced out for readability

// A rotameter is registered by the scale printed on it, in the unit printed on it, and the
// accuracy its maker states as a fraction of full scale. valve is true where the meter carries its
// own metering valve, so the line needs no separate throttle.

//                              ["name"             part_no       unit    scale     accuracy  valve]

// Dwyer Rate-Master RMB-51-SSV, from Global Test Supply's listing (read 2026-11-29): 2-20 SCFH of
// air, +/-3 % of full scale, a stainless steel metering valve at its inlet (bottom), 100 psi and
// 130 F, 1/4 in connections on the RMB body.
gas_meter_dwyer_rmb_51_ssv     = ["Dwyer RMB-51-SSV", "RMB-51-SSV", "SCFH", [2, 20],  0.03,     true ];

gas_meters = [gas_meter_dwyer_rmb_51_ssv];

function gas_meter_name(type) = type[0];
function gas_meter_part_number(type) = type[1];
function gas_meter_unit(type) = type[2]; // "SCFH" or "L/min", as printed on the scale
function gas_meter_scale(type) = type[3]; // [low, high] in that unit
function gas_meter_accuracy(type) = type[4]; // fraction of full scale
function gas_meter_has_valve(type) = type[5];

use <../utils/gas_supply.scad>;
// L/min per unit of the scale.
function gas_meter_lpm_per_unit(type) =
  gas_meter_unit(type) == "SCFH" ? gas_lpm_per_scfh()
  : assert(gas_meter_unit(type) == "L/min", str(gas_meter_name(type), ": no conversion for a scale in ", gas_meter_unit(type)))
    1;
function gas_meter_scale_lpm(type) = gas_meter_scale(type) * gas_meter_lpm_per_unit(type);

use <../utils/registries.scad>;
function gas_meter_by_name(name) = registry_by_name(gas_meters, name, "ssslnb");
