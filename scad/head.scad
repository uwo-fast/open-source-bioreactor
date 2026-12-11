/**
 * @file head.scad
 * @brief Head subassembly for the open-source-bioreactor
 * @author Cameron K. Brooks
 * @copyright 2026
 *
*/

use <utils/bolt_pattern.scad>;
use <utils/facets.scad>;
use <utils/elastomer.scad>;
use <bayonet-port-scad/utils/oring_gland.scad>;
use <utils/stirred_tank.scad>;
use <utils/gas_supply.scad>;
use <utils/meridian.scad>;
use <custom/sheet_gasket.scad>;
use <custom/gasket_cutter.scad>;

use <custom/motor_mount.scad>;
use <bayonet-port-scad/custom/bayonet_port.scad>;
use <custom/impeller.scad>;
use <custom/sparger.scad>;
use <custom/bearing_blank.scad>;
use <custom/draft_tube.scad>;
use <custom/baffle_cage.scad>;
use <custom/condenser_coil.scad>;
use <custom/sampler.scad>;
use <custom/gl_port_cap.scad>;
use <iso4796-bottle-scad/iso4796.scad>;

include <purchased/dc_motors.scad>;
include <purchased/gearboxes.scad>;
include <purchased/vessels.scad>;
include <bayonet-port-scad/purchased/atlas_probes.scad>;
include <purchased/thermocouple_probes.scad>;
include <purchased/aluminum_tubes.scad>;
include <bayonet-port-scad/purchased/orings.scad>;
include <purchased/heat_set_inserts.scad>;
include <purchased/steel_tubes.scad>;
include <purchased/shaft_couplings.scad>;
include <purchased/shafts.scad>;
include <purchased/stir_bars.scad>;
include <purchased/gasket_sheets.scad>;
include <purchased/printers.scad>;
include <purchased/hose_clamps.scad>;
include <purchased/gas_filters.scad>;
include <purchased/check_valves.scad>;
include <purchased/gas_meters.scad>;

include <bayonet-port-scad/custom/bayonet_interfaces.scad>;
include <custom/impellers.scad>;

include <NopSCADlib/core.scad>;
include <NopSCADlib/vitamins/inserts.scad>; // F1BM4 type + insert()
include <NopSCADlib/vitamins/screws.scad>; // M4_cap_screw type + screw()
include <purchased/set_screws.scad>; // after screws.scad - the rows bind M4_grub_screw
include <purchased/air_pumps.scad>;
include <purchased/peri_pumps.scad>;
include <NopSCADlib/vitamins/ball_bearings.scad>; // BB608 type + bb_diameter()/bb_width()
use <NopSCADlib/vitamins/shaft_coupling.scad>;

// Preview only: the standalone preview computes the joint with the frame accessors rather than
// hard-coding it.
use <frame.scad>;

// Internal values and tessellation settings, not build choices. See utils/facets.scad.
/* [Hidden] */
z_fight = $preview ? 0.05 : 0; // z-fighting avoidance for preview
// Tessellate by feature size. head() sets these again: $fn is dynamically scoped and `use`
// resolves it differently between OpenSCAD versions, so on a newer binary a head rendered from
// another file would otherwise inherit that file's $fn.
$fn = 0;
$fa = facet_angle();
$fs = facet_size();

/* [Part Render Selection] */

// Overrides all other render flags
render_all = true;
// The printed lid, with its ports, pockets and gasket recess
render_lid = false;

// The purchased gearmotor, drawn in place on its mount
render_motor = false;
// The printed mount that holds the motor above the lid
render_motor_mount = false;
// Motor mount piece for a per-part export; the mount prints in three pieces
motor_mount_part_to_render = "all"; // ["all", "base_plate", "face_plate", "middle_stand"]
// Heat-set inserts in the lid for the motor mount; they stay in place once set
render_motor_mount_inserts = false;
// Motor mount screws, which are removed at every service
render_motor_mount_screws = false;
// The purchased coupler joining the gearbox shaft to the reactor shaft
render_shaft_coupler = false;
// The 608 bearing in the lid pocket
render_bearing = false;
// The 316 SS shaft, bought at a stock length; the motor mount height takes up the surplus
render_ext_shaft = false;
// The printed impellers on the shaft
render_impeller = false;
// The stir bar on the punt, a purchased part; magnetic drive only
render_stir_bar = false;
// The plug bolted over the bearing pocket when there is no shaft; the lid print is the same
render_bearing_blank = false;
// The airlift draft tube, standing on the jar floor; airlift only
render_draft_tube = false;
// The wall baffle cage, for builds that use it instead of lid baffle plates
render_baffle_cage = false;
// Baffle cage part: the cage in the jar, the hoops or blades alone in place, or one print file at the origin as it sits on the bed
baffle_cage_part_to_render = "cage"; // [cage, hoops, blades, hoop_top, hoop_bottom, blade]
// How far the cage blades are slid inward, as when passing through the mouth; 0 is against the glass, in mm
baffle_cage_slide = 0;
// Impeller for a per-part export: one of the pair, or the top half of a split one; the two are mirror images, so different parts
impeller_to_render = "both"; // [both, lower, upper, lower_half, upper_half]
// The grub screws holding each impeller to the shaft
render_set_screws = false;
// The bayonet lock rings alone, to show the channels hidden in an assembled lid
render_bayonet_lock = false;
// The pin half of every TUBE port (gas and dosing)
render_tube_pinlock = false;
// The pin half of the thermocouple port
render_thermocouple_pinlock = false;
// The pin half of both Ø16 Atlas probe ports
render_probe_pinlock = false;
// Limits the pin halves above to one port, by function ("air_in", "baffle_1"); "" is every port
port_to_render = "";
// A blank (a pin with no bore) for an empty port, named by its interface ("std"); "" is none
blank_port_to_render = "";
// Baffle plate segment to render; undef renders all of them interlocked, as assembled
baffle_segment_to_render = undef;
// The Atlas probes, hanging in their collets
render_probes = false;
// The pin half of each baffle port, which the baffle plates hang from
render_baffle_pinlock = false;
// The EPDM parts: rim gasket, plug o-ring and port o-rings
render_seals = false;
// The culture at the fill line; not part of render_all because it is not a part
render_culture = false;
// The templates used to cut the rim gasket; a tool, so not part of render_all
render_gasket_cutter = false;
// Gasket cutter disc to render; "all" places both side by side
gasket_cutter_part_to_render = "all"; // [all, outer, inner]
// The sparge ring in the gap between the impellers, and its feed arm
render_sparger = false;
// The purchased 316 riser and its supports; a separate flag so a sparger export is a print file
render_sparge_tubes = false;
// The open dosing tubes next to a loop or arm sparger; for a ring sparger they are its supports
render_dose_tubes = false;
// Exploded view: gap between neighbouring parts of the drive stack and lid ports, along the vessel axis; 0 is assembled
explode = 0;
// The exhaust condenser on air_out, assembled in place
render_condenser = false;
// The turbidity sampler on its port, assembled in place
render_sampler = false;
// Sampler print to render; a single print renders at the origin, in print orientation
sampler_part_to_render = "assembly"; // [assembly, base, top]
// Condenser part to render; a single part renders at the origin, in print orientation
condenser_part_to_render = "assembly"; // [assembly, body, panel, former, puck_bottom, puck_top]

// Draw the 24 bayonet halves on the lid as bare shells in preview; renders are unaffected
fast_bayonet_preview = true;
$bayonet_shell_only = $preview && fast_bayonet_preview;

// -----

/* [Vessel Selection] */

// The jar this lid fits; parameter sets refer to it by name, so it is a name, not a row
reactor_vessel_name = "jar_10L_220x305"; // [jar_10L_220x305, jar_1gal_180x197, jar_6p5gal_305x470, jar_1p5L_112x215, jar_1gal_155x251]
// Looked up from the name, not chosen
/* [Hidden] */
reactor_vessel = vessel_by_name(reactor_vessel_name);
assert(
  !is_undef(reactor_vessel),
  str("No registered vessel is named \"", reactor_vessel_name, "\". See scad/purchased/vessels.scad.")
);

/* [Lid Parameters] */

// Height of the lid plug (the part inside the jar neck)
lid_plug_height = 10;
// Radial allowance for the lid to fit on the jar
lid_radial_allowance = 0.4;
// Applies at the plug edge, between ports, and at the flange outer edge for the joint posts
// Minimum lid wall around a bore, in mm
lid_holes_offset = 2.0;
// The flanges stand on the outer face of the lid; the wall between their bores is lid_holes_offset
// Minimum clearance between two neighbouring port flanges, in mm
lid_flange_gap = 1.0;
// Allowance for the bearing and shaft holes
bearing_hole_allowance = 0.2;

/* [Lid Seal Parameters] */

/** How the lid seals to the jar.
 * - The pressure seal is a flat sheet gasket recessed into the lid flange and compressed against
 *   the top of the glass. A fire-polished lip is crowned (vessel_rim_radius()), so the gasket
 *   covers the whole lip and the compressed area is the band formed by the crown.
 * - The plug o-ring centres the plug in the neck and backs up the gasket against splash. It is
 *   not a pressure seal: its radial squeeze depends on the jar bore, which is not a controlled
 *   dimension, so it is sized toward the loose end.
 * Squeeze ranges are from Apple Rubber Table A, static seals: 19-33% axial, 14-23% radial at this
 * cord. https://www.applerubber.com/src/pdf/section4-seal-types-and-gland-design-tables.pdf
 */

// Its thickness sets the recess depth and its hardness the gasket factor (head_gasket_factor())
// The registered sheet the rim gasket is cut from
lid_gasket_sheet = sheet_epdm_1p6_60a;
// Fraction of the sheet thickness the recess compresses; 25% is mid-range for a soft sheet
lid_gasket_compression = 0.25;
// Land between the gasket and each edge of the flat top of the glass, for the flange to bear on
lid_gasket_land_margin = 1.0;
// Seating force grows with width and stiffness with width squared, and all of it is on the glass
// Maximum rim gasket width, in mm
lid_gasket_width_max = 6;
// Narrower gaskets are fiddly to cut and do not stay in the recess; reported, not enforced
lid_gasket_width_min = 3;
// Derived: any registered ring whose free ID stretches 0-5% onto this jar's groove. The groove is
// sized from the mouth, so each ring fits one mouth.
// The o-ring centring the lid plug; undef derives it from the mouth
lid_plug_oring = undef;
// Radial squeeze; low in the 14-25% range because a stretched ring thins by about half its stretch
lid_plug_oring_squeeze = 0.18;

/* [Bearing Parameters] */

// The registered bearing the pocket is cut from, plus bearing_hole_allowance
shaft_bearing = BB608; // McMaster 6153K71, 440C stainless, sealed, trade no. 608-2RS

// Seals the leak path up the shaft bore and out around the rim. It sits on the OUTER race, which
// does not turn. The race faces of a 608 are flush, so a face gasket would be clamped against
// steel turning at shaft speed. Its ID matches the bearing OD (22 on 22), so it seats at 0%
// stretch; head() checks this.
// The seal on the bearing's outer diameter
bearing_oring = oring_22x1p5_epdm;

// A radial gland cut outward from the pocket wall, sized from the radial column of Table A.
function head_bearing_gland_diameter() =
  oring_rod_gland_diameter(bb_diameter(shaft_bearing), oring_cross_section(bearing_oring));
function head_bearing_gland_length() = oring_gland_width(oring_cross_section(bearing_oring));
// Centred in the pocket depth, so there is wall on either side
function head_bearing_gland_z() = bb_width(shaft_bearing) / 2;

/* [Drive Selection] */

// Drive type. shaft: a shaft through the lid. magnetic: a stir bar on the punt, driven by magnets
// on a fan under the base. none: only the gas mixes the culture. airlift: none plus a draft tube.
// All except shaft remove the motor, mount, coupling, bearing and bearing seal.
head_drive = "shaft"; // [shaft, magnetic, none, airlift]
// Lid centre: bearing (bearing pocket, shaft bore and mount inserts) or plain.
// Auto selects bearing for a shaft or magnetic drive (the blank plugs it) and plain otherwise.
head_lid_center = "auto"; // [auto, bearing, plain]
function head_lid_center_selected(lid_center, drive) =
  lid_center != "auto" ? lid_center : head_gas_driven(drive) ? "plain" : "bearing";
// Gas is the only drive: a bubble column or an airlift.
function head_gas_driven(drive) = drive == "none" || drive == "airlift";
// A bearing lid with any drive other than shaft is open to the culture until the blank plugs it.
function head_blank_carried(drive, lid_center) =
  drive != "shaft" && head_lid_center_selected(lid_center, drive) == "bearing";
// The stir bar a magnetic drive turns, centred on the punt
head_stir_bar = stir_bar_38x8;
// Gap between the blank boss and the pocket floor, so the blank flange seats on the lid first
bearing_blank_seat = 0.2;

/* [Motor & Gearbox Selection] */

// The registered motor; the gearbox is taken from its row
head_motor = motor_36pg_3429_19_en;
// undef selects this file's row; an explicit undef argument does not trigger a default argument
function head_motor_selected(motor) = is_undef(motor) ? head_motor : motor;

/* [Shaft Parameters] */

// Gap between the punt and the bottom of the shaft; a collision clearance, not a mixing clearance
shaft_jar_punt_clearance = 5;
// Its length sets how far the shaft protrudes above the lid, and so the mount height.
// The impeller shaft; undef takes the shortest registered row that still engages the coupling
head_shaft = undef;
// Gap between the gearbox shaft and the impeller shaft inside the coupler, in mm. Two rigid shafts
// that touch load the gearbox bearings, and every part tolerance is absorbed by this gap
shaft_shaft_coupling_offset = 3;
// The registered coupling joining the gearbox output shaft to the impeller shaft
shaft_coupler = shaft_coupler_8x8_rigid;

/* [Motor Mount Parameters] */

// Outer diameter of the mount body: the gearbox diameter plus a wall on each side. It could grow
// to 42 before the base inserts reach the bearing pocket.
function head_motor_mount_body_diameter(gearbox) =
  gearbox_diameter(gearbox) + 2 * motor_mount_wall_thickness;
// Wall thickness of the mount body; also sets the flange and raised face heights
motor_mount_wall_thickness = 10;
// Clearance between the telescoping parts, for printed fit
motor_mount_coupling_allowance = 0.2;
// Number of facets for the mount body (must be divisible by 4)
motor_mount_facets = 20;
// Heat-set, because the mount is removed at every service and a printed thread would not survive
// that. The hole size and the screw length both come from this row.
// The heat-set insert the mount screws into
motor_mount_base_insert = insert_m4x4p7_ss;
// The screw into that insert; its size must match the insert
motor_mount_base_screw = M4_cap_screw;
// Applies to the insert holes and the bearing pocket, and keeps them from leaking into the culture
// Minimum lid thickness under a blind pocket, in mm
lid_blind_pocket_floor_min = 3.0;

/* [Impeller Parameters] */

// The relations and their citations are in utils/stirred_tank.scad; the impeller types and their
// process numbers are in custom/impellers.scad.

// In the literature D/T uses the bore, not the outer diameter. These three parameters default to
// undef, which takes the standard layout from the lower impeller's row in custom/impellers.scad. A
// number set here is a departure from it, and head() echoes it as one.
// Impeller diameter as a fraction of the vessel bore (D/T); undef takes the type's standard
impeller_bore_ratio = undef;
// A pair of six-blade disc turbines, the standard fermentation configuration. A radial impeller
// keeps its flow pattern against the sparger gas at 3x the gas stream power, where an axial one
// needs 8x (Oldshue p. 228); see docs/agitation.md.
// The registered type of the lower impeller
head_impeller_lower_type = impeller_rushton_6;
// A pitched blade here, for the circulation the light needs, is the hybrid listed in
// dev/future-work.md; pbt_45_4 is the one with a Po correlation.
// The registered type of the upper impeller
head_impeller_upper_type = impeller_rushton_6;

// Nearest measured shape; an over-estimate, since twist lowers Po (Patwardhan, Kumaresan)
// The row whose power number is used when the type has none
head_impeller_po_fallback = impeller_folded_axial_4;

// Width of each fin blade
impeller_fin_width = 4;
// Reasoned, not cited: thick enough to bridge between the blades when the turbine prints on them
// Thickness of the disc on a disc turbine, in mm
impeller_disc_thickness = 2.4;
// Printed standing on its blades, the disc of a disc turbine overhangs the whole ring between
// hub and blades. Split at the disc mid-plane, each half prints on its half-disc with no overhang,
// and one half flipped onto the other makes the impeller. Printed and run at 70 mm.
// Print a disc turbine as two identical halves pinned with filament; false prints it whole, on supports
impeller_split_disc = true;
// Reasoned, not cited: sized for 1.75 mm filament, as printed holes come out undersize; printed and fitted
// Diameter of the filament-pin holes that align the halves of a split turbine, in mm
impeller_pin_diameter = 2.0;
// Depth of each filament-pin hole in a half, in mm
impeller_pin_depth = 4;
// Ring joining the blade tips; it prints as an overhang and nothing needs it, so it is off
impeller_tip_ring = false;
// Size of the centre hub; the set screw threads through it, so it sets the thread engagement
impeller_hub_radius = 10;
// The set screw holding each impeller to the shaft
impeller_set_screw = set_screw_m4x6_316;
// Set screw angles around the collar
impeller_set_screw_at = [0, 120];
// The screws thread into the collar rather than the hub, which keeps them clear of the fins at
// any blade count, twist or phase
// Height of the set-screw collar above the blades, in mm
impeller_collar_height = 8;
// Added to the tap hole for print calibration; printed holes come out undersize
impeller_set_screw_allow = 0;
// Diametral allowance for the shaft hole; the bore is a slip fit and the set screws locate it
impeller_shaft_allow = 0.4;
// Off because two impellers must be positioned along one shaft, and a tapered bore has to be
// pushed to its depth rather than set there.
// Diametral taper of the bore from top to bottom
impeller_shaft_draft = 0;
// Centre to centre spacing of the two impellers, in impeller diameters; undef takes the type's standard
impeller_spacing_factor = undef;

// A design choice: the two impellers are mirror images and always pump in opposite directions.
// At +1 the lower pumps up, the upper pumps down, and the flows meet in the gap. This is the only
// arrangement where a single sparge ring sits in both discharges (Birch & Ahmed).
// Which way the shaft turns, right-handed about +Z: +1 counter-clockwise seen from above
head_shaft_rotation = 1;
// Lower impeller centreline off the floor, in impeller diameters; undef takes the type's standard
impeller_clearance_factor = undef;

// The values the build uses: a parameter where one is set, otherwise the standard layout of the
// lower impeller. The layout is stored relative to T, so setting only D/T leaves the clearance and
// spacing where the standard puts them in the tank.
// A build sets $impeller_bore_ratio (bioreactor.scad's impeller_bore_ratio), which wins over the
// parameter here. It is a special variable so that it reaches every function that sizes the
// impeller, inside head() and out, without an argument on each.
function head_layout_type() = head_impeller_lower_type;
function head_raw_bore_ratio() = is_undef($impeller_bore_ratio) ? impeller_bore_ratio : $impeller_bore_ratio;
function head_impeller_bore_ratio() =
  is_undef(head_raw_bore_ratio()) ? impeller_tank_bore_ratio(head_layout_type()) : head_raw_bore_ratio();
function head_impeller_clearance_factor() =
  is_undef(impeller_clearance_factor)
    ? impeller_tank_clearance_ratio(head_layout_type()) / head_impeller_bore_ratio()
    : impeller_clearance_factor;
function head_impeller_spacing_factor() =
  is_undef(impeller_spacing_factor)
    ? impeller_tank_spacing_ratio(head_layout_type()) / head_impeller_bore_ratio()
    : impeller_spacing_factor;
assert(
  impeller_has_tank(head_layout_type())
  || !(is_undef(head_raw_bore_ratio()) || is_undef(impeller_clearance_factor) || is_undef(impeller_spacing_factor)),
  str(impeller_name(head_layout_type()), " has no standard layout; set impeller_bore_ratio, impeller_clearance_factor and impeller_spacing_factor")
);

// A fraction of capacity, so it scales across all registered jars; the deviation from the
// literature value of 0.8 is reported.
// Fraction of the jar capacity filled with culture
culture_fill_fraction = 0.865;
// Averaging window for a shaft speed measurement, in seconds; sets the encoder speed resolution
encoder_speed_window = 0.1;

/* [Thermocouple Mount Parameters] */

// Height of the thermocouple mount
thermocouple_mount_height = 20;

// NPT threads wedge rather than bottom out; 0.5 is hand-tight on a printed thread (bench result)
// Fraction of the probe's threaded body engaged in its mount, 0 to 1.
thermocouple_thread_engagement = 0.5;

/* [Bayonet Lock Parameters] */

// How each port is drawn on its lock: "locked" as assembled, or "entry" before it is turned
port_position = "locked"; // [locked, entry]

/* [Port Assignment] */

// The port at each bayonet lock, in order around the lid: [function, type, bore_radius, probe].
// FUNCTION identifies the port and is the key head_port_index() looks up; all baffles use
// "baffle". Types:
//   "tube"         -> generic bayonet port, bore_radius sets the through-hole
//   "probe"        -> atlas probe holder (flex collet), bore 0, fourth slot the registered probe
//   "thermocouple" -> NPT thread mount, bore_radius the through-hole, fourth slot the probe
//   "baffle"       -> blind port carrying a swirl baffle, bore 0; count must divide the port count
//   "sampler"      -> the turbidity sampler (custom/sampler.scad), whose base is the pin; the
//                     port riser is its dip tube, so bore_radius is the riser bore, as for a tube
//   "blank"        -> an empty port closed by a blank; made by head_ports_walled(), not listed

// A rigid tube from the lid port down into the sparge ring socket; it is the only support for
// the ring. Defined above the port tables because they are bored for it.
// The registered tube the sparger hangs from
sparge_riser_tube = sparger_riser();

// A guide, not a grip: a ground steel tube does not hold in a printed bore the way flexible
// tubing does
// Bore radius of the tube ports, cut for the riser, in mm
tube_port_riser_bore = steel_tube_od(sparge_riser_tube) / 2 + 0.2; // 0.2 as the bearing hole takes

// The rod seal closing the gap around the riser; its ID equals the tube OD, which head() checks
tube_port_riser_oring = oring_4x1p5_epdm;

// The twelve-port table. Nested, so no parameter set can carry it.
head_port_set_full = [
  ["air_out",     "tube",         tube_port_riser_bore], //   0 deg
  ["baffle",      "baffle",       0           ], //  30
  ["do_probe",    "probe",        0, do_lab_g2], //  60      opposite the air inlet
  ["temperature", "thermocouple", 3, mcmaster_1245N31_thermocouple_probe], //  90  beside DO, which compensates from it
  ["ph_probe",    "probe",        0, ph_lab_g2], // 120      away from the dosing lines
  ["baffle",      "baffle",       0           ], // 150
  ["sampler",     "sampler",      tube_port_riser_bore], // 180   opposite the condenser on air_out at 0
  ["dose_2",      "tube",         tube_port_riser_bore], // 210
  ["air_in",      "tube",         tube_port_riser_bore], // 240   the sparger hangs from this one
  ["baffle",      "baffle",       0           ], // 270
  ["dose_1",      "tube",         tube_port_riser_bore], // 300
  ["dose_4",      "tube",         tube_port_riser_bore], // 330
];

// No baffles, and one dosing line instead of three. Tubes and instruments alternate, so the ring
// hangs from three tubes 120 degrees apart rather than from one side. The thermocouple is 1/8 NPT
// so it fits a mini, one port from DO.
// The six-port table a narrow jar carries
head_port_set_reduced = [
  ["do_probe",    "probe",        0, do_lab_g2], //   0 deg  opposite the air inlet
  ["air_out",     "tube",         tube_port_riser_bore], //  60
  ["temperature", "thermocouple", 3, mcmaster_3872K129_thermocouple_probe], // 120  one port from DO
  ["air_in",      "tube",         tube_port_riser_bore], // 180   the sparger hangs from this one
  ["ph_probe",    "probe",        0, ph_lab_g2], // 240
  ["dose_1",      "tube",         tube_port_riser_bore], // 300
];

// The port set this lid carries; undef derives it from the mouth, a table fixes it.
head_ports = undef;

// The available port sets, largest first, so the search picks the fullest set that fits.
function head_port_sets() = [head_port_set_full, head_port_set_reduced];

// Whether the flanges of a port set clear each other on this mouth; the worst adjacent pair
// decides. `uniform` checks a lid that gives every port the std interface.
function head_port_set_fits(vessel_opening_diameter, ports, uniform = false) =
  let (
    _n = len(ports),
    _chord = 2 * head_port_circle_radius(vessel_opening_diameter, ports) * sin(180 / _n)
  )
    min([
      for (i = [0:_n - 1])
        _chord
        - bayonet_flange_radius(head_port_interface(ports[i], uniform))
        - bayonet_flange_radius(head_port_interface(ports[(i + 1) % _n], uniform))
    ]) >= lid_flange_gap
    && min([
      for (i = [0:_n - 1])
        _chord
        - bayonet_port_hole_radius(head_port_interface(ports[i], uniform))
        - bayonet_port_hole_radius(head_port_interface(ports[(i + 1) % _n], uniform))
    ]) >= lid_holes_offset;

// The largest set that fits, using the smallest interface each port can take.
function head_port_set_for(vessel_opening_diameter) =
  let (_fit = [for (p = head_port_sets()) if (head_port_set_fits(vessel_opening_diameter, p)) p])
    len(_fit) == 0 ? undef : _fit[0];

// Whether this lid has room for std on every port, so any port can take any function and only one
// face o-ring size is needed. This usually costs nothing, because std-std pairs already set the
// size of the twelve-port circle.
function head_ports_uniform(vessel_opening_diameter, ports) =
  head_port_set_fits(vessel_opening_diameter, ports, true);

// The smallest mouth a set fits, to 0.01 mm, by bisection. The chord grows with the mouth, so the
// fit is monotonic. undef if the set fits no mouth under 400 mm.
function head_port_set_min_mouth(ports, uniform = false, lo = 40, hi = 400) =
  !head_port_set_fits(hi, ports, uniform) ? undef
  : hi - lo <= 0.01 ? hi
  : let (_mid = (lo + hi) / 2)
    head_port_set_fits(_mid, ports, uniform)
      ? head_port_set_min_mouth(ports, uniform, lo, _mid)
      : head_port_set_min_mouth(ports, uniform, _mid, hi);

// The port table for this lid, with the interface fixed on each row, because uniformity is a
// property of the lid, not of a port.
function head_ports_for(vessel_opening_diameter) =
  let (_set = is_undef(head_ports) ? head_port_set_for(vessel_opening_diameter) : head_ports)
    is_undef(_set)
      ? undef
      : let (_u = head_ports_uniform(vessel_opening_diameter, _set))
        [for (p = _set) [p[0], p[1], p[2], p[3], head_port_interface(p, _u)]];
function head_ports_n(vessel_opening_diameter) = len(head_ports_for(vessel_opening_diameter));

// The bayonet interface of a port is derived from what has to pass through the port.

// Wall the pin half keeps around its bore.
port_bore_wall = 2;

// Smallest first, so the search returns the smallest interface that works; only std when uniform.
function head_interfaces_by_size(uniform = false) =
  uniform ? [bayonet_std] : [bayonet_mini, bayonet_midi, bayonet_std];

// Anything passing through must clear the bore; anything on top (an NPT mount) must fit the flange.
function head_interface_fits(iface, bore, thread) =
  bayonet_interface_radius(iface) - bore >= port_bore_wall
  && (
    is_undef(thread)
    || bayonet_flange_radius(iface) >= npt_thread_major_diameter(thread) / 2 + npt_mount_wall()
  );

// Probe and baffle ports are fixed by what they carry. Every other port takes the smallest
// interface that fits when the lid is short of room, and std when it is not.
function head_interface_for(type, bore, thread = undef, uniform = false) =
  type == "probe" || type == "baffle"
    ? bayonet_std
    : let (_fit = [for (i = head_interfaces_by_size(uniform)) if (head_interface_fits(i, bore, thread)) i])
      len(_fit) == 0 ? undef : _fit[0];

// A resolved row carries its own interface, which takes precedence.
function head_port_interface(port, uniform = false) =
  !is_undef(head_port_pinned_interface(port))
    ? head_port_pinned_interface(port)
    : head_interface_for(
        head_port_type(port),
        head_port_bore_radius(port),
        head_port_type(port) == "thermocouple" && !is_undef(head_port_probe(port))
          ? thermocouple_probe_thread(head_port_probe(port))
          : undef,
        uniform
      );

// The largest interface in use; the port circle and the plug groove are both derived from it.
function head_widest_interface(ports) =
  let (
    _used = [for (p = ports) head_port_interface(p)],
    _holes = [for (i = _used) bayonet_port_hole_radius(i)]
  ) _used[search(max(_holes), _holes)[0]];

function head_port_function(port) = port[0]; // its purpose, and its key in this table
function head_port_type(port) = port[1]; // how it is built
function head_port_bore_radius(port) = port[2]; // through-hole, 0 where nothing passes
function head_port_probe(port) = port[3]; // registered probe, "probe" entries only
function head_port_pinned_interface(port) = port[4]; // set by head_ports_for(), undef on a raw row

// Index of the port with this function; there must be exactly one.
function head_port_index(vessel_opening_diameter, fn) =
  let (
    _ports = head_ports_for(vessel_opening_diameter),
    _at = [for (i = [0:len(_ports) - 1]) if (head_port_function(_ports[i]) == fn) i]
  )
    assert(
      len(_at) == 1,
      str("This lid has ", len(_at), " ports for \"", fn, "\"; looking one up by function needs exactly one.")
    ) _at[0];

// Exhaust pressure drop at a given flow, in Pa. Without a condenser it is the hand-cut vent slot,
// treated as an orifice of the tube bore, plus the tube above it. With the coil condenser it is
// the condenser outlet barb bore as an orifice, the narrowest point. An outlet filter is added if
// one is set.
function head_gas_exhaust_pressure(flow, vent_length, condenser = "none") =
  let (_bore = steel_tube_id(sparge_riser_tube))
    (
      condenser == "coil"
        ? stirred_tank_orifice_pressure(stirred_tank_orifice_velocity(flow / 60000, 1, condenser_coil_outlet_bore()))
        : stirred_tank_orifice_pressure(stirred_tank_orifice_velocity(flow / 60000, 1, _bore))
          + gas_tube_pressure_drop(flow, _bore, vent_length)
    )
    + (is_undef(sparge_outlet_filter) ? 0 : gas_filter_pressure_drop(flow, gas_filter_drop_slope(sparge_outlet_filter)));

// ----- the inlet humidifier -----
//
// Heights in mm on the cap's datum: z = 0 at its seal plane (custom/gl_port_cap.scad), with the
// bottle rim a gasket below it. Both tubes stand sparge_riser_proud above their ports for a clamp,
// as the risers do on the lid.
function head_humidifier_base_z() =
  -gasket_sheet_thickness(sparge_humidifier_gasket) - iso4796_height(sparge_humidifier_bottle);
function head_humidifier_tube_top_z() = gl_port_cap_port_top() + sparge_riser_proud;
function head_humidifier_tube_end_z() =
  head_humidifier_base_z() + iso4796_base_thickness(sparge_humidifier_bottle) + sparge_humidifier_tube_clearance;
function head_humidifier_dip_length() = head_humidifier_tube_top_z() - head_humidifier_tube_end_z();
// The outlet stub ends at the underside of the top, as far from the water as it can.
function head_humidifier_outlet_length() = head_humidifier_tube_top_z();

// Height of the water's surface over the bottle's outside base: the height below which the drawn
// bottle holds the fill, by bisection.
function head_humidifier_level(lo = 0, hi = undef, n = 30) =
  let (_hi = is_undef(hi) ? iso4796_height(sparge_humidifier_bottle) : hi, _mid = (lo + _hi) / 2)
    n == 0 ? _mid
    : iso4796_volume_below(sparge_humidifier_bottle, _mid) < sparge_humidifier_fill
      ? head_humidifier_level(_mid, _hi, n - 1)
      : head_humidifier_level(lo, _mid, n - 1);
// Water over the end of the dip tube, in mm.
function head_humidifier_depth() =
  head_humidifier_base_z() + head_humidifier_level() - head_humidifier_tube_end_z();

// The humidifier's cost to the gas at a given flow, in Pa: the water over the dip tube's end, the
// capillary pressure to form a bubble on its bore, and the flow along both tubes. 0 without one.
function head_gas_humidifier_pressure(flow) =
  !sparge_humidifier ? 0
  : let (_bore = steel_tube_id(sparge_riser_tube))
    max(0, head_humidifier_depth()) / 1000 * stirred_tank_medium_density() * 9.81
    + stirred_tank_capillary_pressure(_bore)
    + gas_tube_pressure_drop(flow, _bore, head_humidifier_dip_length() + head_humidifier_outlet_length());

// Gas line pressure at a given flow, in Pa, including the vessel and the exhaust. It is a function
// of flow because the filter drop is linear in flow and dominates.
function head_gas_line_pressure(flow, vessel_pressure, riser_length, vent_length, condenser = "none") =
  vessel_pressure
  + gas_filter_pressure_drop(flow, gas_filter_drop_slope(sparge_inlet_filter))
  + head_gas_humidifier_pressure(flow)
  + gas_tube_pressure_drop(flow, steel_tube_id(sparge_riser_tube), riser_length)
  + check_valve_cracking(sparge_check_valve)
  + gas_valve_pressure_drop(flow, check_valve_cv(sparge_check_valve), vessel_pressure)
  + head_gas_exhaust_pressure(flow, vent_length, condenser);

// ----- the lid under the wall cage -----
//
// The cage hoops are C-shaped, and every probe has to hang in the gap. The hoops pass under the
// lid within reach of the ports, and a probe body, with its lean, extends past them. The gap is
// the sector between the two blades either side of the DO probe, minus a block and its ramp on
// the dovetail side and a block on the other side. A probe outside the gap moves to a port inside
// it that the lid baffle plates no longer use, and every empty port gets a blank.

function head_wall_angle_in(a, from, to) = let (_x = ((a - from) % 360 + 360) % 360) _x > 0 && _x < to - from;
function head_wall_gap(ports, blade_at) =
  let (
    _n = len(ports),
    _step = 360 / len(blade_at),
    _do = [for (i = [0:_n - 1]) if (head_port_function(ports[i]) == "do_probe") i],
    _a = len(_do) == 0 ? undef : _do[0] * 360 / _n,
    _k = is_undef(_a) ? undef : floor((((_a - blade_at[0]) % 360) + 360) % 360 / _step),
    _from = is_undef(_k) ? undef : blade_at[0] + _k * _step
  )
    // From past the ramp on the dovetail side of the blade at `from` (so the lip that holds the
    // flange has the band behind it) to the block side of the next blade
    is_undef(_from) ? undef : [_from + baffle_cage_block() + baffle_cage_taper(), _from + _step - baffle_cage_block()];
function head_ports_walled(ports, blade_at) =
  let (
    _n = len(ports),
    _gap = head_wall_gap(ports, blade_at),
    _in = [for (i = [0:_n - 1]) !is_undef(_gap) && head_wall_angle_in(i * 360 / _n, _gap[0], _gap[1])],
    _free = [for (i = [0:_n - 1]) if (_in[i] && head_port_type(ports[i]) == "baffle") i],
    _movers = [for (i = [0:_n - 1]) if (!_in[i] && head_port_type(ports[i]) == "probe") i]
  )
    assert(!is_undef(_gap), "The wall cage's gap is found from the DO probe's port, and this lid has none.")
    assert(
      len(_movers) <= len(_free),
      str(len(_movers), " probes hang outside the wall cage's gap and only ", len(_free), " baffle ports inside it are free to take them.")
    )
    [
      for (i = [0:_n - 1])
        let (_slot = search(i, _free), _j = len(_slot) == 0 ? undef : _slot[0])
          !is_undef(_j) && _j < len(_movers) ? ports[_movers[_j]]
          : head_port_type(ports[i]) == "baffle" || len(search(i, _movers)) > 0 ? ["blank", "blank", 0, undef, ports[i][4]]
          : ports[i]
    ];
function head_ports_for_baffles(vessel_opening_diameter, baffles) =
  let (_p = head_ports_for(vessel_opening_diameter))
    head_baffles_selected(baffles) == "wall" ? head_ports_walled(_p, wall_baffle_at) : _p;

// The gas feed is the air inlet port, wherever it is placed.
function head_sparge_feed_port(vessel_opening_diameter) = head_port_index(vessel_opening_diameter, "air_in");

// Every printed part for this lid: [name, quantity, the flags that render it alone]. It depends
// on the vessel, so it is defined here; `just export-parts` iterates over it.
function head_print_parts(vessel, lid_flange_height, drive = "shaft", sparger = "auto", lid_center = "auto", condenser = "auto", baffles = "auto") =
  let (
    _sparger = head_sparger_selected(sparger, drive),
    _baffles = head_baffles_selected(baffles, vessel, drive, _sparger),
    _ports = head_ports_for_baffles(vessel_opening_diameter(vessel), _baffles),
    _wall = _baffles == "wall",
    _coil = head_condenser_selected(condenser, _sparger) == "coil",
    _segs = head_baffle_segments(vessel, lid_flange_height, _sparger == "ring")
  )
    concat(
      [["lid", 1, "-D render_lid=true"]],
      // shaft drive parts; a magnetic drive prints the frame carrier and cap instead
      drive != "shaft" ? [] : [
        for (m = ["base_plate", "face_plate", "middle_stand"])
          [str("motor_mount_", m), 1, str("-D render_motor_mount=true -D motor_mount_part_to_render=\"", m, "\"")],
      ],
      // Whole impellers are mirror images, so two parts, not one printed twice. For split
      // impellers, see the function.
      drive != "shaft" ? [] : head_impeller_print_rows(
        stirred_tank_impeller_diameter(vessel_diameter(vessel) - 2 * vessel_thickness(vessel), head_impeller_bore_ratio())
      ),
      // plugs the bearing pocket when there is no shaft drive
      !head_blank_carried(drive, lid_center) ? [] : [["bearing_blank", 1, "-D render_bearing_blank=true"]],
      drive != "airlift" ? [] : [["draft_tube", 1, "-D render_draft_tube=true"]],
      [[str("sparge_", _sparger), 1, "-D render_sparger=true"]],
      // the two sampler prints; the base is the port pin
      len([for (q = _ports) if (head_port_type(q) == "sampler") q]) == 0 ? [] : [
        for (c = ["base", "top"])
          [str("sampler_", c), 1, str("-D render_sampler=true -D sampler_part_to_render=\"", c, "\"")],
      ],
      // coil condenser parts and the two pucks its ends are formed on; the body is the air_out pin
      !_coil ? [] : [
        for (c = ["body", "panel", "former", "puck_bottom", "puck_top"])
          [str("condenser_coil_", c), 1, str("-D render_condenser=true -D condenser_part_to_render=\"", c, "\"")],
      ],
      // One blank per interface on the lid, to close an unused port, plus one for each port the
      // lid leaves empty.
      [
        for (f = head_port_interface_names(_ports))
          [
            str("port_blank_", f),
            1 + len([for (p = _ports) if (head_port_type(p) == "blank" && bayonet_name(head_port_interface(p)) == f) p]),
            str("-D blank_port_to_render=\"", f, "\""),
          ],
      ],
      // the wall cage: two hoops, mirror images, and the blades
      !_wall ? [] : [
        for (c = [["hoop_top", 1], ["hoop_bottom", 1], ["blade", len(wall_baffle_at)]])
          [str("baffle_cage_", c[0]), c[1], str("-D render_baffle_cage=true -D baffle_cage_part_to_render=\"", c[0], "\"")],
      ],
      // Ports, in order around the lid. A baffle plate prints in pieces, so it counts as that many
      // parts; every other port is one part.
      [
        for (i = [0:len(_ports) - 1])
          let (_n = head_port_export_name(_ports, i))
            if (
              head_port_type(_ports[i]) != "baffle" && head_port_type(_ports[i]) != "blank"
              && head_port_type(_ports[i]) != "sampler"
              && !(_coil && head_port_function(_ports[i]) == "air_out")
            )
              [str("port_", _n), 1, str("-D port_to_render=\"", _n, "\"")],
      ],
      // Every baffle port is the same part, so one row with a quantity, rendered from the first
      let (
        _baffles = head_baffle_ports(_ports)
      )
        len(_baffles) == 0
          ? []
          : [
            for (k = [0:_segs - 1])
              [
                str("port_baffle_piece_", k),
                len(_baffles),
                str(
                  "-D port_to_render=\"", head_port_export_name(_ports, _baffles[0]),
                  "\" -D baffle_segment_to_render=", k
                ),
              ],
          ],
      // A tool, not a reactor part, but the rim gasket cannot be cut without it. The base is the
      // same print for every gasket; the other two follow the cut.
      [
        for (g = ["outer", "inner", "base"])
          [str("gasket_cutter_", g), 1, str("-D render_gasket_cutter=true -D gasket_cutter_part_to_render=\"", g, "\"")],
      ]
    );

// The interfaces a port table uses, each once, in the order they first appear.
function head_port_interface_names(ports) =
  let (_n = [for (p = ports) bayonet_name(head_port_interface(p))])
    [for (i = [0:len(_n) - 1]) if (i == 0 || len([for (j = [0:1:i - 1]) if (_n[j] == _n[i]) j]) == 0) _n[i]];

// The name a per-part export uses for a port: its function, or baffle_<index> or blank_<index>.
function head_port_export_name(ports, i) =
  head_port_function(ports[i]) == "baffle" ? str("baffle_", i)
  : head_port_function(ports[i]) == "blank" ? str("blank_", i)
  : head_port_function(ports[i]);

// Ports with a rigid tube in them, which need a seal around it.
function head_port_carries_riser(port) = head_port_type(port) == "tube" || head_port_type(port) == "sampler";

/* [Baffle Parameters] */

// Each plate is centred on its port and no wider than the lock bore allows, so these are partial
// baffles set in from the wall. They still break the swirl, and flow accelerating behind a baffle
// keeps the region from going stagnant.
// https://pmc.ncbi.nlm.nih.gov/articles/PMC8459426/

// The lean is the worst case allowed by the coupling (head_baffle_lean()); the plate narrows to
// keep this clearance.
// Running clearance between the baffle inner edge and the impellers, after the plate lean
baffle_impeller_clearance = 1;
// Clearance between the bottom of the baffle and the glass below it
baffle_floor_clearance = 10;
// Clearance between the jar neck bore and the outer corner of the baffle
baffle_neck_clearance = 1.5;
// Clearance between the lock bore and the plate passing through it during assembly
baffle_bore_clearance = 0.2;
// A set value is still checked against the floor
// How far the plate hangs below its port, in mm; undef extends it to the floor limit
baffle_length = undef;
// A stiffness and dynamics choice, not a strength one: 10 keeps the blade-passing frequency
// crossing below the drive band. Thicker moves it into the band and thinner deflects more. head()
// warns on both.
// Thickness of the baffle plate, in mm
baffle_thickness = 10;
// Printed PETG, for the plate stiffness; derated from ~2.0 GPa bulk
baffle_modulus = 1800; // MPa
// kg/m^3, PETG
baffle_density = 1270;
// Height over which the round bottom face of the port blends into the plate
baffle_transition_height = 10;

// Splitting the plate for printing. A full-depth plate is the tallest and most slender part in the
// model, and it prints along the port axis, so a piece is limited by how tall it can stand on its
// own footprint. That is a print quality limit, not a bed size limit. The joint is a local
// reduction in section, and head() reports its cost.

// A piece stands on its own section plus a brim of the same width on each side
baffle_brim_spread = 3;
// A judgement, based on the plate section alone, since a tip piece is more slender than the piece
// carrying the port flange.
// How tall a printed piece may stand per unit of footprint
baffle_slenderness = 4;
// Upper limit: the smallest build height of any registered printer, minus room for a brim
baffle_segment_height_ceiling = min([for (p = printers) printer_build_z(p)]) - 10;

// Includes the port stack. Based on the widest plate the port bore will pass, so the limit is a
// property of the port, not the vessel.
// Tallest a printed baffle piece may stand, in mm
baffle_segment_height_max =
  min(
    baffle_segment_height_ceiling,
    baffle_brim_spread * baffle_slenderness
      * max(bayonet_baffle_width(head_interface_for("baffle", 0), baffle_thickness, baffle_bore_clearance), baffle_thickness)
  );
// Number of pieces each plate splits into; undef derives it from the limit above, a number fixes it
baffle_segments = undef;
// The dovetail slides across the plate width and is blind at the far end. The neck is the only
// material crossing the joint plane, so it is the parameter and the depth follows from it.
// Socket wall on each side of the dovetail, in mm; four perimeters with a 0.4 nozzle
baffle_joint_lip = 1.6;
// The neck: the material that crosses the joint
baffle_joint_neck = 4.2;
// Degrees off vertical; shallow, so the engagement does not come at the expense of the neck
baffle_joint_flare = 10;
// Slide fit between tail and socket; flank clearance only, the end faces meet
baffle_joint_allowance = 0.1;

/* [Baffle Cage Parameters] */

// Standard baffles instead of lid plates: four at T/12, T/72 off the wall, floor to surface, on
// two hoops that pass through the mouth with the blades slid in (custom/baffle_cage.scad). The lid
// baffle ports then take blanks, and a probe outside the hoop gap moves into one of them.

// Lid-hung plates or the wall cage; auto uses the cage wherever it fits the build, otherwise plates
head_baffles = "auto"; // [auto, lid, wall]
// The cage fits with a shaft or magnetic drive, a sparger other than the ring, a lid with baffle
// ports to take any probe outside the hoop gap, and enough travel for a blade to slide free
// between its detents.
function head_wall_cage_fits(vessel, drive, sparger) =
  (drive == "shaft" || drive == "magnetic") && sparger != "ring"
  && len(head_baffle_ports(head_ports_for(vessel_opening_diameter(vessel)))) > 0
  && baffle_cage_travel(vessel_diameter(vessel) / 2 - vessel_thickness(vessel), vessel_opening_diameter(vessel) / 2)
    >= baffle_cage_travel_min();
// head() and head_print_parts() resolve auto using the full build and pass the result down. A
// helper given auto has no vessel, so it uses the plates.
function head_baffles_selected(baffles, vessel = undef, drive = "shaft", sparger = "arm") =
  baffles != "auto" ? baffles
  : !is_undef(vessel) && head_wall_cage_fits(vessel, drive, sparger) ? "wall"
  : "lid";
// Angles of the cage blades, in degrees, equally spaced between the lit windows of the frame,
// whose light strips are at 105-165 and 285-345 deg (frame.scad, light_places)
wall_baffle_at = [0, 90, 180, 270];
// Clearance from the underside of the top hoop to the culture surface, in mm
wall_baffle_surface_clearance = 1;
// Clearance from the bottom hoop footing to the floor at its inner edge, in mm
wall_baffle_floor_clearance = 0.2;
// Clearance from the slid-in bottom bars, including detents, to the floor below them, in mm
wall_baffle_bar_floor_clearance = 0.5;
// Clearance from the cage to the glass everywhere except its pads, in mm
wall_baffle_glass_clearance = 1;
// Clearance from the hoops and bar tips to the tubes and thermocouple hanging inside them, in mm
wall_baffle_hardware_clearance = 1;

/* [Sparger Parameters] */

// The ring goes in the gap between the impellers. Birch & Ahmed 1997 place a ring in the impeller
// discharge, and a converging pair (head_shaft_rotation) puts both discharges in the gap. 1.4 D is
// the ring they tested, the equal-swept-volume radius, and the largest that passes the mouth. Hole
// size and count are chosen for spacing and against fouling, not for even flow (Rewatkar & Joshi
// 1993: negligible effect near the impeller).

// ring: a ring between the impellers. arm: an arm off the air inlet riser, ending under the lower
// impeller with its holes facing down. loop: the riser tube bent into a C under the lower impeller.
// Sparger type; auto selects the arm with a drive and the ring with none
head_sparger = "auto"; // [auto, ring, arm, loop]
function head_sparger_selected(sparger, drive) = sparger != "auto" ? sparger : head_gas_driven(drive) ? "ring" : "arm";
// Distance of the arm holes below the underside of the lower impeller, in mm
sparge_cap_drop = 10;
// Clearance between the end of the arm and the shaft, in mm
sparge_cap_shaft_clearance = 5;
// Clearance from the ring to the baffles inside it and to the mouth it passes through; a static fit
sparge_ring_clearance = 1.25;
// Ring position in the gap: 0 at the lower impeller collar, 1 at the upper impeller
sparge_ring_gap_fraction = 0.5;
// With no drive the ring sits on the floor instead, with its underside this far above the highest
// glass below it. This allows for a support cut slightly long, and for wiping under it.
// Gap under the floor-mounted ring, in mm
sparge_ring_floor_gap = 10;
// The airlift draft tube stands on the floor around everything hanging from the lid. Sparged
// inside, it is the riser, and the annulus outside it is the downcomer. The ring, inside its feet
// or its wall, centres it. Print it in clear material, or it shades the core.
// Wall of the draft tube, in mm
draft_tube_wall = 2;
// Clearance from the draft tube to the probes, thermocouple and risers inside it, in mm
draft_tube_hardware_clearance = 2;
// How many feet the draft tube stands on
draft_tube_feet = 3;
// Reasoned, not cited: on a wide jar the equal-area gaps can raise a tube so high it barely loops
// Minimum fraction of the culture depth the tube must span
draft_tube_span_min = 0.5;
// Width of each foot, around the tube, in mm
draft_tube_foot_width = 8;
// Fillet on each side of a foot where it meets the tube, to stop the corner cracking; a short foot
// uses its own length.
// Fillet on each side of a draft tube foot, in mm
draft_tube_foot_fillet = 6;
// The feed socket is this tube standing up, so its bore is the riser bore and its outside is the
// bore plus this wall, which is also the wall the socket keeps around the riser.
// Wall around the sparger socket bore, in mm; with the slip allowance this keeps the tube at 6.4
sparge_wall = 1.1;
// Octagonal outside: flats to drill into, and no crown to bridge
sparge_tube_facets = 8;
function sparge_bore() = steel_tube_od(sparge_riser_tube); // a single passage, the riser bore
// The feed socket is the tube standing up, so the tube is the socket bore plus a wall.
function sparge_tube() = sparge_feed_bore + 2 * sparge_wall;  // across FLATS
// Number of concentric rings; with more than one they are spaced at equal area
sparge_ring_count = 1;
// Position of the innermost ring when there is more than one, as a fraction of the outermost
sparge_inner_fraction = 0.35;
// Angle of the cleaning gap opposite the feed
sparge_split_angle = 14;
// Reasoned, not cited: short of a full turn by enough for a hex key to reach the end plug along
// the tube.
// Angle the loop C runs around from where the hook meets it, in degrees
sparge_loop_sweep = 300;
// Caps each cut end of the ring, self-tapping into a pilot hole
sparge_plug_screw = sparger_screw();

// Hidden to the next marker: registry row references a parameter set cannot name, derived values,
// and fixed design constants.
/* [Hidden] */
// Emit the breakthrough probes used by the check-holes tests. Off for a normal render.
sparge_hole_probes = false;
// Gas holes, drilled radially inward on the ring (Birch & Ahmed) and downward on the arm and loop.
// Smaller holes make smaller bubbles, and bubble size accounted for the fivefold kLa spread Uyar
// measured. Orifice velocity times open area equals the bore velocity, 5.42 m/s at 0.5 vvm on
// jar_10L, so no hole size or count stays within both Barbosa's 5.4 m/s and an open area of 1;
// 1 mm x 16 was at that limit. 1 mm printed too small, so 1.2 mm x 16 runs at 3.76 m/s with an open area of 1.44.
// Its 24 Pa per hole still exceeds the 18 Pa velocity head in the bore, which 3 mm holes did not.
// 3 mm was chosen against fouling, which the culture photos do not show on the sparger
// (docs/agitation.md).
sparge_hole_diameter = 1.2;
sparge_hole_count = 16;
// The loop feeds its holes along one bore to a dead end, where the ring has two paths, so with 16
// holes the far end bubbled more weakly on the bench. 11 holes bring the total hole area below the
// bore area (0.99) and double the pressure drop across each hole (50 Pa against 24), at 5.47 m/s,
// slightly above Barbosa's 5.4. The ring stays at 16 because an odd count puts a hole in its split.
sparge_loop_hole_count = 11;
// Ports that drop a tube to the ring to steady it: every tube port except the feed. Each tube is
// capped at the ring and has a hole higher up, cut at the bench and not modelled.
// Derived from the table, since the port set for a narrow jar has no pair of dosing ports.
function head_sparge_support_ports(vessel_opening_diameter, condenser = "none") =
  let (_p = head_ports_for(vessel_opening_diameter))
    [for (i = [0:len(_p) - 1])
      if (head_port_type(_p[i]) == "tube" && head_port_function(_p[i]) != "air_in"
        && !(condenser != "none" && head_port_function(_p[i]) == "air_out")) i];
// The socket fit comes from sparger.scad and is shared with the bench puck; a -D here changes only
// the lid's.
// Allowance on the socket bore over the riser
sparge_socket_allow = sparger_socket_allow();
// Bore of the socket the riser drops into, taken from the tube
sparge_feed_bore = steel_tube_od(sparge_riser_tube) + sparge_socket_allow;
// Depth of every socket; the riser sits at the bottom
sparge_socket_depth = sparger_socket_depth();
// The arm hangs from one riser, so its socket has a boss, and the ring plug screw self-taps
// through it to grip the tube. The ring rests on five risers and needs neither.
// Wall of that boss, which the screw passes through
sparge_cap_boss_wall = sparger_boss_wall();
// Lead-in chamfer at each socket mouth. sparger() limits it against the wall it removes; the bore
// below is unchanged.
sparge_socket_chamfer = sparger_socket_chamfer();
// The arm or loop hangs from its riser alone and seals on it with a press fit: a deeper feed
// socket whose bore tapers from a slip fit at the mouth to this much under the riser at the bottom
sparge_hung_socket_depth = sparger_hung_socket_depth();
sparge_socket_press = sparger_socket_press();
// The hose clamp on the riser; its band width sets how far the tube protrudes.
sparge_riser_clamp = clamp_sae4_316_5p16;
// Bare tube on either side of the band, so the whole clamp sits on the riser
sparge_riser_clamp_lead_in = 3.5;

// How far a tube protrudes above the top of its port, from the registered clamp. Flexible tubing
// needs a few diameters of engagement, and this is 3.7.
sparge_riser_proud = hose_clamp_band_width(sparge_riser_clamp) + 2 * sparge_riser_clamp_lead_in;
// The sterile inlet filter; its pressure drop slope is an upper bound from the bench, see the registry
sparge_inlet_filter = gas_filter_cp_1594522;
// Exhaust filter. undef matches this build: the headspace vents into the room through a support
// tube. If set, head() calculates the exhaust drop; if not, head() reports the pressure budget.
sparge_outlet_filter = undef;
// What fits the air_out port. coil: the coil condenser, whose body is the port pin, so the port has
// no tube and the headspace exits through the coil. none: a tube hangs from the port and the
// headspace vents through a slot cut in it. auto selects the coil unless the ring needs the
// air_out tube as one of its supports.
head_condenser = "auto"; // [auto, none, coil]
function head_condenser_selected(condenser, sparger) =
  condenser != "auto" ? condenser : sparger == "ring" ? "none" : "coil";
// The coil tubing, and the rod seal on each of its two ends where they pass through the panel
condenser_coil_tube = aluminum_tube_by_name("3/16x0.028");
condenser_coil_end_seal = oring_4p5x1p5_epdm;
// The flow meter. Its scale and accuracy come from its row, and so does whether it carries the
// valve that throttles the pump.
sparge_flow_meter = gas_meter_dwyer_rmb_51_ssv;
// The check valve; cracking pressure and Cv both come from its row
sparge_check_valve = check_valve_cp_5011521;
// The inlet humidifier, between the sterile filter and the riser: a lab bottle of water under the
// GL port cap (custom/gl_port_cap.scad). The gas goes down a steel dip tube in one port, bubbles up
// through the water and leaves through a stub in the other. false takes it out of the line.
sparge_humidifier = true;
// The humidifier's bottle, from the ISO 4796-1 registry
sparge_humidifier_bottle = iso4796_by_capacity(500);
// The sheet the cap's rim gasket is cut from. The cap is screwed down by hand, so its squeeze is
// not set, and the bottle rim is taken a full sheet below the cap's seal plane.
sparge_humidifier_gasket = sheet_epdm_1p6_60a;
// Reasoned, not cited: half the bottle's nominal capacity. The surface stays in the straight wall,
// well under the shoulder, and the gas space over it is more than three times the column the
// bubbles rise through, so splash falls back short of the outlet port.
// Water in the humidifier, in mL
sparge_humidifier_fill = 250;
// Reasoned, not cited: enough that the end stays off the glass when the cut is a few mm out, so
// the gas leaves it freely, and little enough that nearly all the water stands over it.
// Gap between the end of the humidifier's dip tube and the bottle floor, in mm
sparge_humidifier_tube_clearance = 10;
// A choice: 1 vvm, the top of the metering band. The holes, the line and the pump are reported
// against it. A build that ran at another rate sets it (bioreactor.scad's design_vvm).
// Aeration rate the holes are reported against, in volumes of gas per volume of liquid per minute
sparge_design_vvm = 1;
// undef reports no run point. A build that ran sets it (bioreactor.scad's run_rpm), and head()
// then reports the drive, transfer and gas figures at that speed.
// Impeller speed a run held, in rpm
head_run_rpm = undef;
// A choice: from the design rate down to an eighth of it, the round fraction nearest the bottom of
// the meter's scale on jar_10L (2 SCFH is 0.116 vvm there).
// Range the gas metering has to cover, in vvm
sparge_vvm_band = [0.125, 1];
// The air pump
head_air_pump = air_pump_resun_35w;
// The dosing pump; the model only uses the tube it pumps through
head_dosing_pump = peri_pump_kamoer_nkp;
// Ports the dosing pump feeds. They are numbered, not named acid, base or media, because the user
// chooses what each carries. The twelve-port set has 1, 2 and 4, keeping the printed numbers after
// the sampler took the dose 3 port; the six-port set for a narrow-mouthed jar has only dose_1
dosing_pump_functions = ["dose_1", "dose_2", "dose_4"];

/* [Probe Port Parameters] */

// Collet-specific values; every probe dimension comes from the registered probe in head_ports.
// Wall of the probe collet, in mm
probe_port_collet_wall_thickness = 1.2;
// Grip fit; 0.5 was tried twice and was tight, 0.6 stuck
probe_port_collet_body_allowance = 0.6;
// The same fit on the hex the probe connector passes through, one size up from the body
probe_port_collet_connector_allowance = 0.6;
// Clearance slot cut around each flex tab, which lets the tab move
probe_port_collet_tab_gap = 1.0;
// How far each flex tab is pressed inward, so the probe is held by spring force, not a press fit
probe_port_collet_tab_deflection = 0.5;
// Radius of the top corners of the tab window, which the collet body carries around the opening
probe_port_collet_window_radius = 2;
// Relief hole at the foot of each slot, where the tab bends. The slot is half the gap wide, too
// narrow for a nozzle to round, so this hole spreads the corner at the root of the tab instead
probe_port_collet_tab_relief = 1.0;
// Atlas specify "approximately 60 ml/min"; the probe consumes the oxygen it measures. This is a
// property of the sensing principle, so it is defined here and not in the registry.
// Flow a galvanic DO probe needs past its membrane, mL/min
do_probe_flow_requirement = 60;

// The DO probe leans outward to shed bubbles from its membrane. The lean is derived: the largest
// value up to this limit that the jar internals allow (scanned, since the bounds close from both
// sides), and 0 where nothing clears, so the reach asserts report the real conflict.
// Maximum outward lean of the DO probe, in degrees
do_probe_port_tilt_max = 4.5;
// Yokogawa specify a pH bulb at least 15 degrees above horizontal, and the long pH probe would
// intersect the sparge ring at any lean
// Lean of the pH probe, in degrees; 0 is vertical
ph_probe_port_tilt_degrees = 0;
// Collet standoff below the coupling, before the probe diameter is added to it
probe_port_transition_length = 25;

/* [Color Parameters] */

// First colour for 3D prints
prints1_color = "DarkSlateGray";
// Second colour for 3D prints
prints2_color = "SlateBlue";

module dummy() {
  // stop the customizer detection from here onwards
}

// Build choices, as [name, value] pairs resolved against the defaults above. A key given with the
// value undef ("derive it") is distinct from a key not given ("use the head.scad default").
function head_build(build, key, fallback) =
  let (_hit = [for (kv = build) if (kv[0] == key) kv])
    len(_hit) == 0 ? fallback : _hit[0][1];

// The lid is a flange that sits on the rim and carries the joint, and a plug that enters the mouth
// and carries the ports. The port circle is as far out as a bore can go while leaving
// lid_holes_offset to the plug edge.
function head_lid_thickness(lid_flange_height) = lid_flange_height + lid_plug_height;
function head_lid_plug_diameter(vessel_opening_diameter) = vessel_opening_diameter - lid_radial_allowance;
// `ports` is passed only by the set search, which cannot look up the table it is choosing.
function head_port_circle_radius(vessel_opening_diameter, ports = undef) =
  head_lid_plug_diameter(vessel_opening_diameter) / 2
  - bayonet_port_hole_radius(
    head_widest_interface(is_undef(ports) ? head_ports_for(vessel_opening_diameter) : ports)
  )
  - lid_holes_offset;

// Mount base screws: clearance holes through the mount flange, insert holes in the lid.
function head_motor_mount_screw_hole_diameter() = screw_clearance_radius(motor_mount_base_screw) * 2;
function head_motor_mount_screw_radius(body_diameter) =
  get_base_screw_separation_radius(body_diameter, head_motor_mount_screw_hole_diameter());

// The lip type of this jar. A ground lip is a flat annulus, and the gasket is inset on it with a
// land on each side. A crowned lip has no flat or land, so the gasket covers it and the crown
// presses into it.
function head_lip_is_flat(rim_arc_radius) = rim_arc_radius == 0;

function head_gasket_rim_width(vessel_wall_thickness) =
  vessel_wall_thickness - 2 * lid_gasket_land_margin;

// Ground lip: inset on the flat, with the width limited. Crowned lip: covered from the bore out
// past the lip footprint. The width limit does not apply to a crown, where only the contact band
// is compressed; see head_lip_contact_width().
function head_gasket_width(vessel_wall_thickness, rim_arc_radius) =
  head_lip_is_flat(rim_arc_radius)
    ? min(head_gasket_rim_width(vessel_wall_thickness), lid_gasket_width_max)
    : 2 * rim_arc_radius + lid_gasket_land_margin;
function head_gasket_inner_radius(vessel_opening_diameter, rim_arc_radius) =
  head_lip_is_flat(rim_arc_radius)
    ? vessel_opening_diameter / 2 + lid_gasket_land_margin
    : vessel_opening_diameter / 2;
function head_gasket_outer_radius(vessel_opening_diameter, vessel_wall_thickness, rim_arc_radius) =
  head_gasket_inner_radius(vessel_opening_diameter, rim_arc_radius)
  + head_gasket_width(vessel_wall_thickness, rim_arc_radius);

// The compressed width: the gasket width on a flat lip. On a crown, it is the chord the lip makes
// when it presses in by the same fraction of thickness the recess would compress on a flat lip.
function head_lip_contact_width(vessel_wall_thickness, rim_arc_radius, sheet) =
  head_lip_is_flat(rim_arc_radius)
    ? head_gasket_width(vessel_wall_thickness, rim_arc_radius)
    // The crown is rigid, so it presses into the gasket by the full travel.
    : let (_d = head_gasket_travel(sheet))
        2 * sqrt(max(2 * rim_arc_radius * _d - _d * _d, 0));

// Mean diameter of that band; on a crown it is centred on the crown, not on the gasket.
function head_lip_contact_mean_diameter(vessel_opening_diameter, vessel_wall_thickness, rim_arc_radius) =
  head_lip_is_flat(rim_arc_radius)
    ? head_gasket_inner_radius(vessel_opening_diameter, rim_arc_radius)
      + head_gasket_outer_radius(vessel_opening_diameter, vessel_wall_thickness, rim_arc_radius)
    : vessel_opening_diameter + 2 * rim_arc_radius;

// Force the joint must apply on the contact band. Exported, because the gasket belongs to the head
// and the bolt count to the assembly. Reported, never asserted; see utils/elastomer.scad.
function head_gasket_seating_force(vessel_opening_diameter, vessel_wall_thickness, sheet, rim_arc_radius) =
  gasket_seating_force(
    gasket_sheet_shore_a(head_gasket_sheet(sheet)),
    head_lip_contact_width(vessel_wall_thickness, rim_arc_radius, sheet),
    gasket_sheet_thickness(head_gasket_sheet(sheet)),
    head_lip_contact_mean_diameter(vessel_opening_diameter, vessel_wall_thickness, rim_arc_radius),
    lid_gasket_compression
  );
function head_gasket_depth(sheet) = gasket_sheet_thickness(head_gasket_sheet(sheet)) * (1 - lid_gasket_compression);
// The rest of the same thickness: how far the joint has to compress the gasket.
function head_gasket_travel(sheet) =
  gasket_sheet_thickness(head_gasket_sheet(sheet)) * lid_gasket_compression;

// Gasket factor m, ASME BPVC.VIII.1-2019 Table 2-5.1: 0 self-energizing, 0.50 below 75A Shore,
// 1.00 at or above; y is 0 psi below 75A, so this sheet has no minimum seating stress. The sheet
// is an argument so the bolt count follows the sheet the lid is cut for. undef means the head
// default, resolved here because an explicit undef does not trigger a default argument (and
// `undef < 75` is false).
function head_gasket_sheet(sheet) = is_undef(sheet) ? lid_gasket_sheet : sheet;
function head_gasket_factor(sheet) = gasket_sheet_shore_a(head_gasket_sheet(sheet)) < 75 ? 0.5 : 1.0;

// z = 0 is the OUTER face of the lid and the flange lies between it and the rim, so every depth
// measured from the vessel in this file goes through this function.
function head_punt_top_depth(lid_flange_height, vessel_internal_height) =
  lid_flange_height + vessel_internal_height;
// The lean of a port; any port other than the two probe ports hangs vertically.
function head_probe_tilt(port, do_tilt) =
  head_port_function(port) == "do_probe"
    ? do_tilt
    : head_port_function(port) == "ph_probe" ? ph_probe_port_tilt_degrees : 0;

// Position of the probe axis at distance `length` along its lean, in the meridional half-plane
// (radius from the shaft, height in the head() frame). The lean is radial, so this is a straight
// line.
function head_probe_axis_at(vessel_opening_diameter, lid_flange_height, length, tilt) =
  [
    head_port_circle_radius(vessel_opening_diameter) + length * sin(tilt),
    -head_lid_thickness(lid_flange_height) - length * cos(tilt),
  ];

// The two segments of a probe inside the vessel: the collet with the body inside it, and the tip.
function head_probe_runs(probe, vessel_opening_diameter, lid_flange_height, tilt) =
  let (
    _shoulder = bayonet_probe_port_collet_drop(probe, probe_port_transition_length)
      + atlas_probe_body_height(probe),
    _tip = _shoulder + atlas_probe_tip_height(probe)
  )
    [
      [
        head_probe_axis_at(vessel_opening_diameter, lid_flange_height, 0, tilt),
        head_probe_axis_at(vessel_opening_diameter, lid_flange_height, _shoulder, tilt),
        atlas_probe_body_dia(probe) / 2 + probe_port_collet_wall_thickness,
      ],
      [
        head_probe_axis_at(vessel_opening_diameter, lid_flange_height, _shoulder, tilt),
        head_probe_axis_at(vessel_opening_diameter, lid_flange_height, _tip, tilt),
        atlas_probe_tip_dia(probe) / 2,
      ],
    ];

// Height of the sparge ring: in the gap between the lower impeller collar and the upper impeller
// blades or, with no drive, on the floor. floor_rise is the height of the glass under the ring
// above the lowest point of the floor (head_ring_floor_rise).
function head_sparge_ring_z(impeller_diameter, drive = "shaft", floor_rise = 0) =
  head_gas_driven(drive) ? floor_rise + sparge_ring_floor_gap + sparge_tube_extent() / 2 :
  let (
    _clearance = stirred_tank_clearance(impeller_diameter, head_impeller_clearance_factor()),
    _bottom = _clearance + head_impeller_span(head_impeller_lower_type, impeller_diameter) / 2 + head_impeller_collar(head_impeller_lower_type, impeller_diameter),
    _top = _clearance + stirred_tank_impeller_spacing(impeller_diameter, head_impeller_spacing_factor())
      - head_impeller_span(head_impeller_upper_type, impeller_diameter) / 2
  )
    _bottom + sparge_ring_gap_fraction * (_top - _bottom);

// Height of the arm holes: sparge_cap_drop below the lower impeller blades.
function head_sparge_cap_z(impeller_diameter) =
  stirred_tank_clearance(impeller_diameter, head_impeller_clearance_factor())
  - head_impeller_span(head_impeller_lower_type, impeller_diameter) / 2
  - sparge_cap_drop;
// How far the arm extends in from the port circle: to the shaft, minus the shaft clearance.
function head_sparge_cap_reach(mouth, shaft_diameter) =
  head_port_circle_radius(mouth) - shaft_diameter / 2 - sparge_cap_shaft_clearance;
// Holes along the arm at the minimum pitch, at least one; the elbow uses the first 1.5 tube
// widths.
function head_sparge_cap_holes(reach) =
  max(1, floor(sparge_arm_bored(reach, sparger_bend(sparge_tube()), sparger_plug_depth()) / (sparger_pitch_ratio_floor() * sparge_hole_diameter)));

// The loop: the arm riser with its elbow turned inward, bent into a C around the shaft at arm
// height, so the gas rises into the lower impeller all the way around rather than on one side. It
// hangs from that riser alone. Its radius is Birch & Ahmed's 1.4 D where nothing is in the way.
// It hangs among the baffles, which are fitted to the lid first, so it gives way to them. It stays
// inside their inner edge by the lean they can swing through at its height, plus the lean its own
// riser allows by the same rule, plus the static ring clearance. This assumes the plates reach its
// height, which is the safe side. It has to pass through the mouth, and its hook has to start
// inside the end of the elbow, so the elbow always turns inward.
// Distance from a point to a segment, in plan.
function head_point_segment_distance(p, a, b) =
  let (_t = max(0, min(1, (p - a) * (b - a) / ((b - a) * (b - a))))) norm(p - (a + _t * (b - a)));
// Each bound as [what sets it, radius]; the loop uses the smallest.
function head_sparge_loop_bounds(mouth, lid_flange_height, vessel_internal_height, vessel_punt_height, impeller_diameter, baffles = "auto") =
  concat(
    [
      ["Birch & Ahmed's 1.4 D", stirred_tank_sparge_ring_equal_volume_ratio() * impeller_diameter / 2],
      ["the mouth", mouth / 2 - sparge_ring_clearance - sparge_tube_extent() / 2],
      ["the hook", sparge_loop_largest(head_port_circle_radius(mouth), sparger_bend(sparge_tube()))],
    ],
    len(head_baffle_ports(head_ports_for_baffles(mouth, baffles))) == 0 ? [] : [[
      "the baffles",
      head_port_circle_radius(mouth)
      - head_baffle_width(mouth, impeller_diameter, head_baffle_lean(lid_flange_height, vessel_internal_height, vessel_punt_height, impeller_diameter), false) / 2
      - head_baffle_lean_at(lid_flange_height, vessel_internal_height, vessel_punt_height, head_sparge_cap_z(impeller_diameter))
      - head_riser_lean_at(lid_flange_height, vessel_internal_height, vessel_punt_height, head_sparge_cap_z(impeller_diameter))
      - sparge_ring_clearance - sparge_tube_extent() / 2,
    ]]
  );
function head_sparge_loop_radius(mouth, lid_flange_height, vessel_internal_height, vessel_punt_height, impeller_diameter, baffles = "auto") =
  min([for (b = head_sparge_loop_bounds(mouth, lid_flange_height, vessel_internal_height, vessel_punt_height, impeller_diameter, baffles)) b[1]]);

// Every AXISYMMETRIC obstacle a hanging part has to miss, as annuli in the (radius, height)
// half-plane. See utils/meridian.scad for why that is enough. The arm is not on the list. It sits
// only at the air inlet bearing, where nothing else hangs, so an annulus over its radial span
// would report a collision with every probe at every other port. Its own clearances (floor, shaft
// and stir bar) are checked where it is placed. The loop IS on the list as a whole ring, since it
// is a C around the axis; its feed and hook are treated like the arm. The impellers are listed
// only for the shaft drive, the only drive that turns them.
function head_reach_obstacles(vessel_opening_diameter, lid_flange_height, vessel_internal_height, vessel_punt_height, impeller_diameter, sparger = "ring", ring_z = undef, ring_r = undef, baffles = "auto", drive = "shaft") =
  let (
    _floor_z = -head_floor_depth(lid_flange_height, vessel_internal_height, vessel_punt_height),
    _swept = head_impeller_swept_radius(impeller_diameter),
    _clearance = stirred_tank_clearance(impeller_diameter, head_impeller_clearance_factor()),
    _lower = head_impeller_span(head_impeller_lower_type, impeller_diameter),
    _upper = head_impeller_span(head_impeller_upper_type, impeller_diameter),
    _spacing = stirred_tank_impeller_spacing(impeller_diameter, head_impeller_spacing_factor()),
    _loop = sparger == "loop",
    _ring_r = !is_undef(ring_r) ? ring_r
      : _loop ? head_sparge_loop_radius(vessel_opening_diameter, lid_flange_height, vessel_internal_height, vessel_punt_height, impeller_diameter, baffles)
      : head_sparge_ring_radius(vessel_opening_diameter),
    _ring_z = !is_undef(ring_z) ? ring_z : _loop ? head_sparge_cap_z(impeller_diameter) : head_sparge_ring_z(impeller_diameter)
  )
    concat(
      drive != "shaft" ? [] : [
        [
          "lower impeller",
          [0, _swept, _floor_z + _clearance - _lower / 2, _floor_z + _clearance + _lower / 2],
        ],
        [
          "upper impeller",
          [0, _swept,
           _floor_z + _clearance + _spacing - _upper / 2,
           _floor_z + _clearance + _spacing + _upper / 2],
        ],
      ],
      sparger != "ring" && !_loop ? [] : [[
        _loop ? "sparge loop" : "sparge ring",
        [_ring_r - sparge_tube_extent() / 2, _ring_r + sparge_tube_extent() / 2,
         _floor_z + _ring_z - sparge_tube_extent() / 2,
         _floor_z + _ring_z + sparge_tube_extent() / 2],
      ]]
    );

// Whether a probe at this lean clears the vessel internals AND still passes through the mouth.
function head_probe_lean_fits(probe, vessel_opening_diameter, lid_flange_height, vessel_internal_height, vessel_punt_height, impeller_diameter, tilt, sparger = "ring", ring_z = undef, baffles = "auto", drive = "shaft") =
  let (
    _runs = head_probe_runs(probe, vessel_opening_diameter, lid_flange_height, tilt),
    _obstacles = head_reach_obstacles(
      vessel_opening_diameter, lid_flange_height, vessel_internal_height, vessel_punt_height, impeller_diameter, sparger, ring_z,
      baffles=baffles, drive=drive
    ),
    _gaps = [
      for (r = _runs)
        for (o = _obstacles)
          let (_g = meridian_clearance(r, o[1])) if (!is_undef(_g)) _g
    ]
  )
    meridian_max_radius(_runs[0]) <= vessel_opening_diameter / 2
    && (len(_gaps) == 0 || min(_gaps) > 0);

// The largest lean up to `want` that this jar allows, scanned down from `want`; 0 if none fits.
function head_probe_tilt_ceiling(probe, vessel_opening_diameter, lid_flange_height, vessel_internal_height, vessel_punt_height, impeller_diameter, want, steps = 45, sparger = "ring", ring_z = undef, baffles = "auto", drive = "shaft") =
  let (
    _ok = [
      for (i = [0:steps])
        let (_t = want * (steps - i) / steps)
          if (head_probe_lean_fits(
                probe, vessel_opening_diameter, lid_flange_height, vessel_internal_height,
                vessel_punt_height, impeller_diameter, _t, sparger, ring_z, baffles, drive
              )) _t
    ]
  )
    len(_ok) == 0 ? 0 : _ok[0];

// Depth of the thermocouple tip below the outer face of the lid. tip_height is the sheath length
// from the end of the threads, so the flange and the mount lie between it and the lid, minus the
// engaged thread.
function head_thermocouple_depth(probe, iface, engagement = thermocouple_thread_engagement) =
  thermocouple_probe_tip_height(probe)
  - bayonet_flange_height(iface)
  - thermocouple_mount_height
  + thermocouple_probe_body_height(probe) * engagement;

// One straight segment, all sensing tip. Uses the interface fixed on the lid, which on a uniform
// lid may be larger than the smallest that fits.
function head_thermocouple_run(probe, iface, vessel_opening_diameter, lid_flange_height) =
  [
    [head_port_circle_radius(vessel_opening_diameter), -head_lid_thickness(lid_flange_height)],
    [head_port_circle_radius(vessel_opening_diameter), -head_thermocouple_depth(probe, iface)],
    thermocouple_probe_tip_dia(probe) / 2,
  ];

// How far below the lid's outer face a probe's deepest point lands. The collet seats the probe at
// one depth; transition, body and tip lean over by the tilt, and the tip's low corner hangs
// r*sin(tilt) below its centreline.
function head_probe_reach(probe, lid_flange_height, tilt) =
  head_lid_thickness(lid_flange_height)
  + (
    bayonet_probe_port_collet_drop(probe, probe_port_transition_length)
    + atlas_probe_body_height(probe)
    + atlas_probe_tip_height(probe)
  ) * cos(tilt)
  + atlas_probe_tip_dia(probe) / 2 * sin(tilt);

// The fill height that holds `litres`, by bisection on the jar profile; 40 halvings resolve the
// tallest registered vessel to below a nanometre.
function head_fill_height_for(vessel_profile, litres, lo, hi, steps = 40) =
  steps <= 0
    ? (lo + hi) / 2
    : let (_mid = (lo + hi) / 2)
      vessel_profile_litres(vessel_profile, vessel_profile[0][1] + _mid) < litres
        ? head_fill_height_for(vessel_profile, litres, _mid, hi, steps - 1)
        : head_fill_height_for(vessel_profile, litres, lo, _mid, steps - 1);

// Jar capacity to the rim, measured from the profile floor at the axis.
function head_vessel_capacity(vessel_profile, vessel_internal_height) =
  vessel_profile_litres(vessel_profile, vessel_profile[0][1] + vessel_internal_height);

// The fill line; the fraction is a fraction of VOLUME, which is how a bioprocess specifies it.
function head_liquid_height(vessel_internal_height, vessel_profile, fill_fraction) =
  head_fill_height_for(
    vessel_profile,
    head_vessel_capacity(vessel_profile, vessel_internal_height) * fill_fraction,
    0, vessel_internal_height
  );

function head_floor_depth(lid_flange_height, vessel_internal_height, vessel_punt_height) =
  head_punt_top_depth(lid_flange_height, vessel_internal_height) + vessel_punt_height;

// The floor limits the plate length; the plate clears the impellers radially by construction. The
// plate hangs from the underside of the port, not the outer face of the lid, and stops short of the
// glass under its own width, which on a punted jar is above the lowest point of the floor.
function head_baffle_max_length(vessel, lid_flange_height, ring) =
  let (
    _r = head_port_circle_radius(vessel_opening_diameter(vessel)),
    _d = stirred_tank_impeller_diameter(vessel_diameter(vessel) - 2 * vessel_thickness(vessel), head_impeller_bore_ratio()),
    _w = head_baffle_width(
      vessel_opening_diameter(vessel), _d,
      head_baffle_lean(lid_flange_height, vessel_internal_height(vessel), vessel_punt_height(vessel), _d),
      ring
    )
  )
    head_floor_depth(lid_flange_height, vessel_internal_height(vessel), vessel_punt_height(vessel))
    - head_lid_thickness(lid_flange_height)
    - head_floor_rise(vessel, _r - _w / 2, _r + _w / 2)
    - baffle_floor_clearance;

function head_baffle_length(vessel, lid_flange_height, ring) =
  is_undef(baffle_length)
    ? head_baffle_max_length(vessel, lid_flange_height, ring)
    : baffle_length;

function head_baffle_segments(vessel, lid_flange_height, ring) =
  is_undef(baffle_segments)
    ? bayonet_baffle_segments(
      head_interface_for("baffle", 0),
      head_lid_thickness(lid_flange_height),
      head_baffle_length(vessel, lid_flange_height, ring),
      baffle_segment_height_max
    )
    : baffle_segments;

// How far the plate can lean at the lower impeller: the coupling fit allowance over the lid
// thickness, extrapolated down to the impeller. It uses bore play alone and ignores the flange face
// contact, so it is a worst case. It uses the shaft drive impeller whichever drive is built, as
// the plate does.
function head_baffle_lean(lid_flange_height, vessel_internal_height, vessel_punt_height, impeller_diameter) =
  head_baffle_lean_at(lid_flange_height, vessel_internal_height, vessel_punt_height,
    stirred_tank_clearance(impeller_diameter, head_impeller_clearance_factor()));
// The same lean at any height above the floor: the coupling play extrapolated down from the lid.
function head_baffle_lean_at(lid_flange_height, vessel_internal_height, vessel_punt_height, height) =
  head_coupling_lean_at(head_interface_for("baffle", 0), lid_flange_height, vessel_internal_height, vessel_punt_height, height);
// Anything hung from a port leans by its coupling play in the same way; the sparge riser uses the
// tube port coupling.
function head_riser_lean_at(lid_flange_height, vessel_internal_height, vessel_punt_height, height) =
  head_coupling_lean_at(head_interface_for("tube", steel_tube_od(sparge_riser_tube) / 2), lid_flange_height, vessel_internal_height, vessel_punt_height, height);
function head_coupling_lean_at(interface, lid_flange_height, vessel_internal_height, vessel_punt_height, height) =
  (head_floor_depth(lid_flange_height, vessel_internal_height, vessel_punt_height)
    - height
    - head_lid_thickness(lid_flange_height))
  * bayonet_allowance(interface) / head_lid_thickness(lid_flange_height);

// Stiffness at the joint plane, as a fraction of the second moment of the solid plate.
function head_baffle_joint_stiffness_ratio() = pow(baffle_joint_neck / baffle_thickness, 3);

// The radius the impeller actually sweeps, as opposed to the diameter the correlations use.
// Anything added outside the blades appears here, and the clearances follow it.
function head_impeller_swept_radius(impeller_diameter) =
  max(impeller_diameter / 2, impeller_hub_radius);

// Axial length of an impeller of this type along the shaft, including the blade thickness.
function head_impeller_span(type, impeller_diameter) =
  impeller_axial_span(type, impeller_diameter, impeller_fin_width);

// A split turbine has no collar. Each half has two set screws in its hub, in the first and third
// gaps between the blades, 120 deg apart as on the collar. The flipped half puts its pair at the
// mirror angles, so the impeller is held by four. A turbine too small for a half to fit the screw
// hole and the pins prints whole, and head() reports it.
function head_impeller_split(type, impeller_diameter) =
  impeller_split_disc && impeller_is_disc(type) && head_impeller_half_fits(type, impeller_diameter);
function head_impeller_half_fits(type, impeller_diameter) =
  let (_span = head_impeller_span(type, impeller_diameter))
    head_impeller_half_screw_z(_span) + head_impeller_set_screw_hole() / 2 < _span / 2
    && impeller_pin_depth < _span / 2;
function head_impeller_set_screw_hole() = (set_screw_tap_radius(impeller_set_screw) + impeller_set_screw_allow) * 2;
function head_impeller_collar(type, impeller_diameter) =
  head_impeller_split(type, impeller_diameter) ? 0 : impeller_collar_height;
function head_impeller_half_screw_at(type) = [0.5, 2.5] * 360 / impeller_blades(type);
// Midway up the part of the half above the half-disc, measured from the joint.
function head_impeller_half_screw_z(span) =
  impeller_disc_thickness / 2 + (span / 2 - impeller_disc_thickness / 2) / 2;
// Flipped about x, angle a maps to -a, so 90 and 270 map onto each other.
function head_impeller_pin_at() = [90, 270];
function head_impeller_pin_radius(hole_radius) = (hole_radius + impeller_hub_radius) / 2;

// Impeller print rows for a shaft drive. A split turbine is one half printed twice, and two split
// turbines of the same type use the same part, so the pair is one row of four. A mirrored half is
// the same half rotated 180 degrees about the shaft.
function head_impeller_print_rows(impeller_diameter) =
  let (_types = [head_impeller_lower_type, head_impeller_upper_type], _pos = ["lower", "upper"])
    head_impeller_split(_types[0], impeller_diameter) && head_impeller_split(_types[1], impeller_diameter)
    && impeller_name(_types[0]) == impeller_name(_types[1])
      ? [["impeller_half", 4, "-D render_impeller=true -D impeller_to_render=\"lower_half\""]]
      : [
        for (i = [0, 1])
          head_impeller_split(_types[i], impeller_diameter)
            ? [str("impeller_", _pos[i], "_half"), 2, str("-D render_impeller=true -D impeller_to_render=\"", _pos[i], "_half\"")]
            : [str("impeller_", _pos[i]), 1, str("-D render_impeller=true -D impeller_to_render=\"", _pos[i], "\"")],
      ];

// The impeller limit keeps the running clearance after the worst-case plate lean. The ring limit
// applies only when the ring is built; the arm runs between two baffles, not outside them.
function head_baffle_width(vessel_opening_diameter, impeller_diameter, lean, ring) =
  min(concat(
    [
      bayonet_baffle_width(head_interface_for("baffle", 0), baffle_thickness, baffle_bore_clearance),
      2 * (head_port_circle_radius(vessel_opening_diameter) - head_impeller_swept_radius(impeller_diameter) - lean - baffle_impeller_clearance),
    ],
    ring ? [head_baffle_ring_limit(vessel_opening_diameter)] : []
  ));

// ----- sparge ring radius, and its effect on the baffles -----
//
// The mouth sets the ring radius. The ring has to pass through the mouth, and both sources want it
// as large as possible (Birch & Ahmed 1.4 D, Rewatkar & Joshi 2 D), so the largest radius the mouth
// allows is the best available. The space outside a full-width baffle is constant, does not grow
// with the mouth, and is too small for the ring, so the baffle gets narrower: head_baffle_width()
// takes a third limit.

// Tube size across corners, where the material is.
function sparge_tube_extent() = sparger_across_corners(sparge_tube(), sparge_tube_facets);

// `cap` is an outer limit set by something else, such as a draft tube the ring must sit inside.
function head_sparge_ring_radius(mouth, cap = undef) =
  let (_mouth = mouth / 2 - sparge_ring_clearance - sparge_tube_extent() / 2)
    is_undef(cap) ? _mouth : min(_mouth, cap);
// Inner radius of the glass on the wall side, at a height above the lowest point of the floor, and
// its minimum between two heights, checked at both ends and at every profile vertex in between.
function head_glass_radius(vessel, z) =
  let (
    _p = vessel_inner_profile(vessel),
    _y = z + vessel_thickness(vessel),
    _r = [
      for (i = [0:len(_p) - 2])
        let (a = _p[i], b = _p[i + 1])
          if (a[1] != b[1] && (a[1] - _y) * (b[1] - _y) <= 0) a[0] + (_y - a[1]) * (b[0] - a[0]) / (b[1] - a[1])
    ]
  ) len(_r) == 0 ? undef : max(_r);
function head_glass_radius_min(vessel, z0, z1) =
  let (
    _t = vessel_thickness(vessel),
    _zs = concat([z0, z1], [for (q = vessel_inner_profile(vessel)) if (q[1] - _t > z0 && q[1] - _t < z1) q[1] - _t])
  ) min([for (z = _zs) head_glass_radius(vessel, z)]);

// Height of the glass between two radii above the lowest point of the floor, which is the datum
// for heights here. It is the highest floor point in that range, at either end or at a profile
// vertex in between.
function head_floor_rise(vessel, r0, r1) =
  let (_xs = concat([r0, r1], [for (q = vessel_inner_profile(vessel)) if (q[0] > r0 && q[0] < r1) q[0]]))
    max([for (x = _xs) vessel_floor_height(vessel, x)]) - vessel_thickness(vessel);
// The same, under the width of the ring
function head_ring_floor_rise(vessel, cap = undef) =
  let (_r = head_sparge_ring_radius(vessel_opening_diameter(vessel), cap))
    head_floor_rise(vessel, _r - sparge_tube_extent() / 2, _r + sparge_tube_extent() / 2);

// ----- airlift draft tube -----
//
// Its bore clears everything hanging inside it between two heights: the probes and thermocouple as
// segments, and the risers straight down from the port circle. The ring sits inside it.
function head_draft_tube_inner_radius(runs, mouth, z_low, z_high) =
  max(concat(
    [head_port_circle_radius(mouth) + steel_tube_od(sparge_riser_tube) / 2],
    [for (r = runs) let (_m = meridian_max_radius_between(r, z_low, z_high)) if (!is_undef(_m)) _m]
  )) + draft_tube_hardware_clearance;
// the ring inside it keeps the same static clearance it keeps to the mouth
function head_draft_tube_ring_cap(inner) = inner - sparge_ring_clearance - sparge_tube_extent() / 2;
// Riser inside, downcomer outside, in mm2.
function head_draft_tube_riser_area(inner) = PI * inner * inner;
function head_draft_tube_downcomer_area(inner, bore) = PI * (pow(bore / 2, 2) - pow(inner + draft_tube_wall, 2));
// The gaps below and above the tube, each giving the turning flow the same area as the downcomer,
// around the tube bore. Chisti & Moo-Young 1987 limit that area to 1.65 times the downcomer area,
// and at equal area the bottom loss coefficient is in the middle of the fit (docs/references.md).
function head_draft_tube_end_gap(inner, bore) =
  head_draft_tube_downcomer_area(inner, bore) / (2 * PI * inner);
// Chisti, Halard & Moo-Young 1988, eq. 18: the loss where the flow turns under the tube, fitted
// over Ad/Ab 0.2 to 1.8.
function head_draft_tube_bottom_loss(ad, ab) = 11.402 * pow(ad / ab, 0.789);

// Radius of each ring: one as far out as the mouth allows, or several at equal area inside it.
function head_sparge_radii(mouth, cap = undef) =
  let (_o = head_sparge_ring_radius(mouth, cap))
    sparge_ring_count == 1
      ? [_o]
      : sparger_equal_area_radii(sparge_ring_count, _o, sparge_inner_fraction * _o);

// Holes on each ring, divided by the area each ring serves.
function head_sparge_holes(mouth, cap = undef) =
  let (_o = head_sparge_ring_radius(mouth, cap))
    sparge_ring_count == 1
      ? [sparge_hole_count]
      : sparger_holes_per_ring(
          sparge_hole_count,
          sparger_area_shares(head_sparge_radii(mouth, cap), _o, sparge_inner_fraction * _o)
        );

// The widest plate that still leaves room for the ring section and a clearance on each side.
function head_baffle_ring_limit(mouth) =
  2 * (mouth / 2 - head_port_circle_radius(mouth) - 2 * sparge_ring_clearance - sparge_tube_extent());

// ----- constraints between the mouth and the bore -----
//
// A jar's mouth and bore are independent. The mouth sets the port circle and the baffle positions;
// the bore sets the impeller and the ring. The four constraints below are functions of (mouth,
// impeller diameter), so the asserts in head() and the feasibility report use the same expression.
// Each returns a clearance; positive is feasible.

function head_ring_baffle_gap(mouth, impeller_diameter, lean, cap = undef) =
  (head_sparge_ring_radius(mouth, cap) - sparge_tube_extent() / 2)
  - (head_port_circle_radius(mouth) + head_baffle_width(mouth, impeller_diameter, lean, true) / 2);

function head_ring_mouth_gap(mouth, impeller_diameter, cap = undef) =
  mouth / 2 - (head_sparge_ring_radius(mouth, cap) + sparge_tube_extent() / 2);

// The impeller itself has to go in through the mouth.
function head_mouth_passes_impeller(mouth, impeller_diameter) =
  mouth - 2 * head_impeller_swept_radius(impeller_diameter) > 0;

// Two of the four apply only if the lid has baffles, and the ring-to-baffle gap only if the ring is
// built. A mouth too narrow for any port set is infeasible regardless of the impeller, and skips
// the other checks. The lean comes from the build: it depends on the jar depth, not the mouth.
function head_mouth_is_feasible(mouth, impeller_diameter, has_baffles, ring, lean) =
  !is_undef(head_ports_for(mouth))
  && (!has_baffles
    || (head_baffle_width(mouth, impeller_diameter, lean, ring) > 0
      && (!ring || head_ring_baffle_gap(mouth, impeller_diameter, lean) > 0)))
  && head_ring_mouth_gap(mouth, impeller_diameter) > 0
  && head_mouth_passes_impeller(mouth, impeller_diameter);

// Solved by sweeping the predicate, so the four constraints are expressed only once.
function head_feasible_mouth_sweep() = [40, 400, 0.25]; // [lo, hi, step] - the range searched
function head_feasible_mouth_count() =
  let (_s = head_feasible_mouth_sweep()) floor((_s[1] - _s[0]) / _s[2]) + 1;
function head_feasible_mouth_at(i) =
  let (_s = head_feasible_mouth_sweep()) _s[0] + i * _s[2];
function head_feasible_mouths(impeller_diameter, has_baffles, ring, lean) =
  let (_s = head_feasible_mouth_sweep())
    [for (m = [_s[0]:_s[2]:_s[1]]) if (head_mouth_is_feasible(m, impeller_diameter, has_baffles, ring, lean)) m];

// Feasibility changes exactly once as the mouth widens (measured over D = 60..180 mm), so the edge
// is found by bisection on the sweep grid rather than a linear scan. Lowest feasible index in
// (lo, hi].
function head_feasible_edge(impeller_diameter, has_baffles, ring, lean, lo, hi) =
  hi - lo <= 1 ? hi
  : let (_mid = floor((lo + hi) / 2))
      head_mouth_is_feasible(head_feasible_mouth_at(_mid), impeller_diameter, has_baffles, ring, lean)
        ? head_feasible_edge(impeller_diameter, has_baffles, ring, lean, lo, _mid)
        : head_feasible_edge(impeller_diameter, has_baffles, ring, lean, _mid, hi);

// [first, last] feasible mouth, or undef if none. An infeasible upper end means an upper constraint
// is active, which the single-change measurement did not cover, so that case scans the full sweep.
function head_feasible_mouth_window(impeller_diameter, has_baffles, ring, lean) =
  let (
    _top = head_feasible_mouth_count() - 1,
    _lo_ok = head_mouth_is_feasible(head_feasible_mouth_at(0), impeller_diameter, has_baffles, ring, lean),
    _hi_ok = head_mouth_is_feasible(head_feasible_mouth_at(_top), impeller_diameter, has_baffles, ring, lean)
  )
  _hi_ok
    ? [head_feasible_mouth_at(_lo_ok ? 0
         : head_feasible_edge(impeller_diameter, has_baffles, ring, lean, 0, _top)),
       head_feasible_mouth_at(_top)]
    : let (_all = head_feasible_mouths(impeller_diameter, has_baffles, ring, lean))
        len(_all) == 0 ? undef : [_all[0], _all[len(_all) - 1]];

// ----- the drive stack, from the outer face of the lid upward -----

// Minimum shaft protrusion above the lid: the impeller-side half of the coupling.
function head_shaft_min_protrusion() = sc_length(shaft_coupler) / 2;

// Shaft length this vessel needs: from the punt up through the lid, plus that protrusion.
function head_shaft_length_needed(lid_flange_height, vessel_internal_height) =
  head_punt_top_depth(lid_flange_height, vessel_internal_height) - shaft_jar_punt_clearance
  + head_shaft_min_protrusion();

// The shortest registered shaft that is long enough; every extra millimetre makes the motor mount
// taller.
function head_shaft_for(lid_flange_height, vessel_internal_height) =
  let (
    _need = head_shaft_length_needed(lid_flange_height, vessel_internal_height),
    _fits = [for (t = shafts) if (shaft_length(t) >= _need) shaft_length(t)]
  )
    len(_fits) == 0 ? undef : [for (t = shafts) if (shaft_length(t) == min(_fits)) t][0];

function head_shaft_selected(lid_flange_height, vessel_internal_height, shaft) =
  is_undef(shaft) ? head_shaft_for(lid_flange_height, vessel_internal_height) : shaft;

function head_shaft_protrusion(lid_flange_height, vessel_internal_height, shaft) =
  shaft_length(head_shaft_selected(lid_flange_height, vessel_internal_height, shaft))
  - (head_punt_top_depth(lid_flange_height, vessel_internal_height) - shaft_jar_punt_clearance);
// The gearbox shaft starts at the pilot boss, not the gearbox face, so the boss is included.
function head_gearbox_shaft_reach(gearbox) =
  (is_undef(gearbox_out_boss(gearbox)) ? 0 : gearbox_out_boss(gearbox)[1]) + gearbox_output_shaft_length(gearbox);
function head_motor_mount_height(lid_flange_height, vessel_internal_height, shaft, motor) =
  head_gearbox_shaft_reach(dc_motor_gearbox(head_motor_selected(motor)))
  + head_shaft_protrusion(lid_flange_height, vessel_internal_height, shaft) + shaft_shaft_coupling_offset;
// top of the motor, which is the highest point of the reactor
// Only the shaft drive adds height above the lid; the blank flange is not counted.
function head_stack_height(lid_flange_height, vessel_internal_height, shaft, motor, drive = "shaft") =
  drive != "shaft" ? 0
  : head_motor_mount_height(lid_flange_height, vessel_internal_height, shaft, motor)
    + dc_motor_body_length(head_motor_selected(motor)) + gearbox_length(dc_motor_gearbox(head_motor_selected(motor)));
// The groove diameter for a given ring in a given mouth, and the ring stretch it causes.
function head_plug_groove_diameter(vessel_opening_diameter, ring) =
  vessel_opening_diameter - 2 * oring_gland_depth(oring_cross_section(ring), lid_plug_oring_squeeze);

function head_plug_oring_stretch(vessel_opening_diameter, ring) =
  oring_stretch(oring_inner_diameter(ring), head_plug_groove_diameter(vessel_opening_diameter, ring));

// The groove and the port bores are cut into the same plug wall. The mouth and the offset cancel,
// so the cross-section limit is a property of the bayonet and the lid, not of any jar.
function head_plug_oring_cord_limit(vessel_opening_diameter) =
  let (_w = head_widest_interface(head_ports_for(vessel_opening_diameter)))
  (lid_radial_allowance / 2 + bayonet_port_hole_radius(_w) - bayonet_lock_bore_radius(_w))
  / (1 - lid_plug_oring_squeeze);

// Below zero stretch the ring sags out of its groove. Above five percent the cross-section thins.
// Above the cross-section limit the groove cuts into the wall the port bores need.
function head_plug_oring_fits(vessel_opening_diameter, ring) =
  let (_s = head_plug_oring_stretch(vessel_opening_diameter, ring))
    _s >= 0 && _s <= 0.05 && oring_cross_section(ring) <= head_plug_oring_cord_limit(vessel_opening_diameter);

function head_plug_oring_for(vessel_opening_diameter) =
  let (_fits = [for (r = orings) if (head_plug_oring_fits(vessel_opening_diameter, r)) r])
    len(_fits) == 0 ? undef : _fits[0];

function head_plug_oring_selected(vessel_opening_diameter, plug_oring) =
  is_undef(plug_oring) ? head_plug_oring_for(vessel_opening_diameter) : plug_oring;

function head_plug_groove_width(vessel_opening_diameter, plug_oring) =
  oring_gland_width(oring_cross_section(head_plug_oring_selected(vessel_opening_diameter, plug_oring)));

// A piston gland: sized from the bore it seals against, not the plug it is cut into, so the ring
// squeeze is set by the glass.
function head_plug_oring_groove_radius(vessel_opening_diameter, plug_oring) =
  head_plug_groove_diameter(
    vessel_opening_diameter, head_plug_oring_selected(vessel_opening_diameter, plug_oring)
  ) / 2;

// Place children at port i, on the port circle and rotated to face outward. `flipped` is for
// callers drawing inside lid_pocketed, which head() flips with rotate([0, 180, 0]), mapping t to
// 180 - t.
module head_port_at(i, vessel_opening_diameter, flipped = false) {
  _angle = i * 360 / head_ports_n(vessel_opening_diameter);
  rotate([0, 0, flipped ? 180 - _angle : _angle])
    translate([head_port_circle_radius(vessel_opening_diameter), 0, 0])
      children();
}

module lid_pocketed(lid_flange_height, vessel_outer_diameter, vessel_opening_diameter, vessel_wall_thickness, joint_outer_diameter, post_pts, post_hole_diameter, shaft_diameter, plug_oring, sheet, lip_arc_radius, mount_body_diameter, seated = true) {

  _ports = head_ports_for(vessel_opening_diameter);
  _n = len(_ports);

  _thickness = head_lid_thickness(lid_flange_height);

  // z = 0 is the outer face of the lid here and the caller flips the part, so the glass-facing
  // side of the flange is its far face, at z = lid_flange_height, where the plug starts.
  _gasket_depth = head_gasket_depth(sheet);
  _plug_groove_w = head_plug_groove_width(vessel_opening_diameter, plug_oring);
  _plug_groove_z = lid_flange_height + lid_plug_height / 2; // mid plug: most land on each side,
  // and clear of the bayonet channels, which are in the half of the coupling nearest this face

  // the rods run through the flange alongside the bolts, so every post on the circle is bored
  bolt_pattern_bores(post_pts, post_hole_diameter, lid_flange_height + z_fight, -z_fight / 2)
    difference() {
      // flange, then the plug that enters the vessel opening
      union() {
        cylinder(d=joint_outer_diameter, h=lid_flange_height);
        translate([0, 0, lid_flange_height])
          cylinder(d=head_lid_plug_diameter(vessel_opening_diameter), h=lid_plug_height);
      }

      // cut out the bearing and shaft hole
      if (seated)
      translate([0, 0, -z_fight / 2])
        union() {
          // shaft hole
          cylinder(d=shaft_diameter + bearing_hole_allowance, h=_thickness + z_fight);

          // bearing pocket
          rotate([0, 0, 30])
            cylinder(d=bb_diameter(shaft_bearing) + bearing_hole_allowance, h=bb_width(shaft_bearing) + z_fight);

          // seal groove around the bearing OD, at mid-depth so there is wall on both sides while
          // the bearing is pushed past the ring
          translate([0, 0, z_fight / 2 + head_bearing_gland_z() - head_bearing_gland_length() / 2])
            cylinder(d=head_bearing_gland_diameter(), h=head_bearing_gland_length());
        }

      // insert holes for the motor mount, blind; the assert in head() keeps them out of the culture
      if (seated)
      for (i = [0:3])
        rotate([0, 0, i * 90])
          translate([head_motor_mount_screw_radius(mount_body_diameter), 0, -z_fight / 2])
            cylinder(r=insert_hole_radius(motor_mount_base_insert), h=insert_hole_length(motor_mount_base_insert) + z_fight / 2);

      // cut out the entry holes for the probes and tubes; each port sizes its own hole so the
      // lock keeps a bearing land against the underside of the lid
      for (i = [0:_n - 1])
        head_port_at(i, vessel_opening_diameter, flipped=true)
          translate([0, 0, _thickness / 2])
            cylinder(r=bayonet_port_hole_radius(head_port_interface(_ports[i])), h=_thickness + z_fight, center=true);

      // rim gasket recess, in the glass-facing face of the flange
      translate([0, 0, lid_flange_height - _gasket_depth])
        difference() {
          cylinder(r=head_gasket_outer_radius(vessel_opening_diameter, vessel_wall_thickness, lip_arc_radius), h=_gasket_depth + z_fight);
          translate([0, 0, -z_fight])
            cylinder(r=head_gasket_inner_radius(vessel_opening_diameter, lip_arc_radius), h=_gasket_depth + z_fight * 3);
        }

      // o-ring groove around the plug
      translate([0, 0, _plug_groove_z - _plug_groove_w / 2])
        difference() {
          cylinder(r=head_lid_plug_diameter(vessel_opening_diameter) / 2 + 1, h=_plug_groove_w);
          translate([0, 0, -z_fight])
            cylinder(r=head_plug_oring_groove_radius(vessel_opening_diameter, plug_oring), h=_plug_groove_w + z_fight * 2);
        }
    }
}

// Whether this port type has a required orientation; a baffle plate and a leaning collet do.
function head_port_is_oriented(type) = type == "baffle" || type == "probe";
// Indices of the ports in a table that carry a baffle.
function head_baffle_ports(ports) = [for (i = [0:len(ports) - 1]) if (head_port_type(ports[i]) == "baffle") i];

// One port pin half, dispatched on its registered type.
module head_port(port, panel_thickness, baffle_width, baffle_length, baffle_segments, do_tilt) {
  _type = head_port_type(port);
  _bore = head_port_bore_radius(port);
  _probe = head_port_probe(port);
  _iface = head_port_interface(port);

  if (_type == "tube") {
    // Labelled by function as well as bore: air_in and air_out share a bore, as do the dosing lines.
    bayonet_port(
      type=_iface,
      part="pin",
      panel_thickness=panel_thickness,
      center_bore_radius=_bore,
      bore_oring=head_port_carries_riser(port) ? tube_port_riser_oring : undef,
      text_labels=true,
      label=str(bayonet_label_text(head_port_function(port)), " \u00d8", _bore * 2)
    );
  } else if (_type == "probe") {
    assert(!is_undef(_probe), "head_port: a \"probe\" entry needs a registered atlas probe in slot 4");
    bayonet_probe_port(
      type=_iface,
      probe=_probe,
      panel_thickness=panel_thickness,
      center_bore_radius=_bore,
      collet_wall_thickness=probe_port_collet_wall_thickness,
      collet_body_allowance=probe_port_collet_body_allowance,
      collet_connector_allowance=probe_port_collet_connector_allowance,
      collet_tab_gap=probe_port_collet_tab_gap,
      collet_tab_internal_deflection=probe_port_collet_tab_deflection,
      collet_window_radius=probe_port_collet_window_radius,
      collet_tab_relief=probe_port_collet_tab_relief,
      tilt_degrees=head_probe_tilt(port, do_tilt),
      transition_length=probe_port_transition_length
    );
  } else if (_type == "baffle") {
    bayonet_baffle_port(
      type=_iface,
      panel_thickness=panel_thickness,
      length=baffle_length,
      thickness=baffle_thickness,
      transition_height=baffle_transition_height,
      bore_clearance=baffle_bore_clearance,
      joint_lip=baffle_joint_lip,
      joint_neck=baffle_joint_neck,
      joint_flare=baffle_joint_flare,
      joint_allowance=baffle_joint_allowance,
      segments=baffle_segments,
      segment=baffle_segment_to_render,
      width=baffle_width
    );
  } else if (_type == "blank") {
    bayonet_port(type=_iface, part="pin", panel_thickness=panel_thickness, text_labels=true, label="BLANK");
  } else if (_type == "thermocouple") {
    assert(
      !is_undef(_probe),
      "head_port: a \"thermocouple\" entry needs a registered probe in slot 4, which is what names its thread"
    );
    bayonet_thermocouple_port(
      type=_iface,
      panel_thickness=panel_thickness,
      center_bore_radius=_bore,
      mount_height=thermocouple_mount_height,
      thread=thermocouple_probe_thread(_probe)
    );
  } else if (_type == "sampler") {
    assert(_iface == bayonet_std, "head_port: the sampler's base is cut as a std pin");
    sampler_pin();
  } else {
    assert(false, str("head_port: unknown port type '", _type, "'"));
  }
}

module head(vessel, lid_flange_height, joint_outer_diameter, post_pts, post_hole_diameter, build = []) {

  // ===== derived =====

  // The vessel fields, read once. The vessel is passed as a row because the head uses seven fields.
  vessel_outer_diameter = vessel_diameter(vessel);
  vessel_opening_diameter = vessel_opening_diameter(vessel);
  vessel_wall_thickness = vessel_thickness(vessel);
  vessel_internal_height = vessel_internal_height(vessel);
  vessel_punt_height = vessel_punt_height(vessel);
  vessel_profile = vessel_inner_profile(vessel);
  lip_arc_radius = vessel_rim_arc_radius(vessel);

  // This file's tessellation, regardless of what the caller set; see utils/facets.scad.
  $fn = 0;
  $fa = facet_angle();
  $fs = facet_size();

  // Resolved before anything reads them. An empty build uses the head.scad parameters.
  _build_fill_fraction = head_build(build, "culture_fill_fraction", culture_fill_fraction);
  _build_shaft = head_build(build, "head_shaft", head_shaft);
  _build_plug_oring = head_build(build, "lid_plug_oring", lid_plug_oring);
  _build_do_tilt_max = head_build(build, "do_probe_port_tilt_max", do_probe_port_tilt_max);
  _gasket_sheet = head_gasket_sheet(head_build(build, "lid_gasket_sheet", lid_gasket_sheet));
  _motor = head_motor_selected(head_build(build, "head_motor", head_motor));
  _design_vvm = head_build(build, "sparge_design_vvm", sparge_design_vvm);
  _run_rpm = head_build(build, "run_rpm", head_run_rpm);
  _build_do_probe = head_build(build, "do_probe", undef);
  _build_ph_probe = head_build(build, "ph_probe", undef);
  _drive = head_build(build, "drive", head_drive);
  _shaft_drive = _drive == "shaft";
  _magnetic = _drive == "magnetic";
  // whether the lid has the bearing pocket and inserts, used by the shaft or plugged by the blank
  _lid_center = head_lid_center_selected(head_build(build, "lid_center", head_lid_center), _drive);
  _seated = _lid_center == "bearing";
  _blank = head_blank_carried(_drive, _lid_center);
  // undef from the build means this file's row, as for the motor
  _build_stir_bar = head_build(build, "stir_bar", undef);
  _stir_bar = is_undef(_build_stir_bar) ? head_stir_bar : _build_stir_bar;
  _sparger = head_sparger_selected(head_build(build, "sparger", head_sparger), _drive);
  _condenser = head_condenser_selected(head_build(build, "condenser", head_condenser), _sparger);
  _coil = _condenser == "coil";
  _ring = _sparger == "ring";
  _loop = _sparger == "loop";
  // the name the report uses for the sparger that is built
  _sparger_noun = _ring ? "ring" : _loop ? "loop" : "arm";
  _baffles = head_baffles_selected(head_build(build, "baffles", head_baffles), vessel, _drive, _sparger);
  _wall = _baffles == "wall";

  // The port table for this lid, resolved once, with any designated probe substituted. This is
  // safe because every "probe" port gets bayonet_std regardless of the probe; it would not be safe
  // for a thermocouple, whose interface depends on its thread.
  _designated = [
    for (p = head_ports_for_baffles(vessel_opening_diameter, _baffles))
      let (
        _swap = head_port_function(p) == "do_probe" ? _build_do_probe
              : head_port_function(p) == "ph_probe" ? _build_ph_probe
              : undef
      )
        is_undef(_swap) ? p : [p[0], p[1], p[2], _swap]
  ];
  _ports = _designated;
  _n = len(_ports);
  head_gearbox = dc_motor_gearbox(_motor);
  _mount_body_d = head_motor_mount_body_diameter(head_gearbox);

  // ----- impeller -----
  // The bore is the volume the impeller mixes and the reference for D/T.
  _vessel_bore = vessel_outer_diameter - 2 * vessel_wall_thickness;

  // Resolved once. head_shaft may fix a row; otherwise the shortest long enough for this vessel.
  _shaft = head_shaft_selected(lid_flange_height, vessel_internal_height, _build_shaft);
  _liquid_height = head_liquid_height(vessel_internal_height, vessel_profile, _build_fill_fraction);
  _baffle_at = head_baffle_ports(_ports);

  // A lid need not have baffles; everything that measures a plate checks this first.
  _has_baffles = len(_baffle_at) > 0;
  // number of baffles: the lid plates or the cage blades
  _baffle_count = _wall ? len(wall_baffle_at) : len(_baffle_at);
  impeller_diameter = stirred_tank_impeller_diameter(_vessel_bore, head_impeller_bore_ratio());

  // ----- airlift draft tube -----
  // Sized before anything else that depends on the ring: around the probes and thermocouple
  // hanging vertically, over the full liquid depth. The DO probe also hangs vertically: its lean
  // moves it out of the shaft's shadow, and inside the riser there is no shaft. The ring goes
  // inside the tube and centres it.
  _airlift = _drive == "airlift";
  _tube_floor_z = -head_floor_depth(lid_flange_height, vessel_internal_height, vessel_punt_height);
  _tube_liquid_z = _tube_floor_z + vessel_punt_height + _liquid_height;
  _tube_inner = !_airlift ? undef : head_draft_tube_inner_radius(
    concat(
      [for (p = _ports) if (head_port_type(p) == "probe")
        each head_probe_runs(head_port_probe(p), vessel_opening_diameter, lid_flange_height, head_probe_tilt(p, 0))],
      [for (p = _ports) if (head_port_type(p) == "thermocouple")
        head_thermocouple_run(head_port_probe(p), head_port_interface(p), vessel_opening_diameter, lid_flange_height)]
    ),
    vessel_opening_diameter, _tube_floor_z, _tube_liquid_z
  );
  _tube_outer = !_airlift ? undef : _tube_inner + draft_tube_wall;
  _ring_cap = !_airlift ? undef : head_draft_tube_ring_cap(_tube_inner);
  _tube_gap = !_airlift ? undef : head_draft_tube_end_gap(_tube_inner, vessel_outer_diameter - 2 * vessel_wall_thickness);
  // from the floor datum: the gap above the highest glass under the wall, and the same gap below
  // the surface
  _tube_bottom = !_airlift ? undef : head_floor_rise(vessel, _tube_inner, _tube_outer) + _tube_gap;
  _tube_top = !_airlift ? undef : vessel_punt_height + _liquid_height - _tube_gap;

  // Ring height above the floor, resolved here because the parts hanging beside it are checked
  // against it, starting with the DO lean.
  _sparge_ring_height = head_sparge_ring_z(impeller_diameter, _drive, head_ring_floor_rise(vessel, _ring_cap));
  // Where the ring sits inside the tube wall, the tube can shift by the ring clearance. Where the
  // ring is only among the feet, the tube can shift as far as the gap between two feet allows.
  _tube_play = !_airlift ? undef
    : _sparge_ring_height + sparge_tube_extent() / 2 > _tube_bottom ? sparge_ring_clearance
    : sparge_ring_clearance / cos(180 / draft_tube_feet);
  // parts hanging inside must clear the wall with the tube shifted to its limit
  _tube_obstacle = !_airlift ? [] : [[
    "draft tube",
    [_tube_inner - _tube_play, _tube_outer, _tube_floor_z + _tube_bottom, _tube_floor_z + _tube_top],
  ]];

  // The DO lean, always derived: the largest lean up to the limit that this jar allows.
  _do_port = [for (p = _ports) if (head_port_function(p) == "do_probe") p];

  _do_tilt =
    len(_do_port) == 0 || _airlift ? 0
    : head_probe_tilt_ceiling(
      head_port_probe(_do_port[0]), vessel_opening_diameter, lid_flange_height,
      vessel_internal_height, vessel_punt_height, impeller_diameter, _build_do_tilt_max,
      sparger=_sparger, ring_z=_loop ? undef : _sparge_ring_height, baffles=_baffles, drive=_drive
    );

  // The range of mouth sizes this jar must fall within. Too small and the ring will not pass; too
  // large and the port circle moves the baffles out until the ring hits them.
  _baffle_lean_at_lower = head_baffle_lean(lid_flange_height, vessel_internal_height, vessel_punt_height, impeller_diameter);
  _feasible = head_feasible_mouth_window(impeller_diameter, _has_baffles, _ring, _baffle_lean_at_lower);

  impeller_radius = impeller_diameter / 2; // radius of the impeller

  // The pair, lower then upper; each type has its own blade, power number and flow number.
  _impeller_types = [head_impeller_lower_type, head_impeller_upper_type];

  // A type without a registered width ratio has no axial span to derive.
  for (t = _impeller_types)
    assert(
      !is_undef(impeller_width_ratio(t)),
      str(
        "head: impeller type \"", impeller_name(t),
        "\" registers no width ratio, so the blade has no axial span to derive. Register one on the ",
        "row, or choose a type that carries it."
      )
    );

  // Axial length of each impeller, including thickness; every vertical budget uses it.
  _impeller_spans = [for (t = _impeller_types) head_impeller_span(t, impeller_diameter)];
  impeller_height_lower = _impeller_spans[0];
  impeller_height_upper = _impeller_spans[1];

  // radius of the shaft hole in the impeller
  impeller_shaft_hole_radius = (shaft_diameter(_shaft) + impeller_shaft_allow) / 2;

  // Clearance between the bore and the shaft, quoted the same way as the bearing fit: the narrow
  // end of the bore against the shaft upper limit, and the wide end against the lower limit.
  _bore_tightest = impeller_shaft_hole_radius * 2 - impeller_shaft_draft - shaft_diameter_max(_shaft);
  _bore_loosest = impeller_shaft_hole_radius * 2 - shaft_diameter_min(_shaft);
  impeller_spacing = stirred_tank_impeller_spacing(impeller_diameter, head_impeller_spacing_factor());

  // How this build compares with the literature. Reported, not asserted.
  _impeller_ratio = stirred_tank_ratio(impeller_diameter, _vessel_bore);
  _ratio_band = stirred_tank_ratio_band();
  _ratio_band_axial = stirred_tank_ratio_band_axial();
  _spacing_band = stirred_tank_spacing_band();

  // Off-bottom clearance as the literature measures it: impeller centreline to the vessel floor,
  // not the shaft collision gap above the punt. It is chosen; the shaft limit is asserted below.
  _impeller_clearance = stirred_tank_clearance(impeller_diameter, head_impeller_clearance_factor());
  _clearance_ratio = stirred_tank_clearance_ratio(_impeller_clearance, impeller_diameter);
  _clearance_band = stirred_tank_clearance_band_fluidfoil();

  // The swept diameter, compared with the one the correlations use; equal by construction.
  _swept = head_impeller_swept_radius(impeller_diameter) * 2;

  // Liquid coverage above the upper impeller, and the space below the lower one for a sparger.
  _upper_impeller_top = _impeller_clearance + impeller_spacing + impeller_height_upper / 2;

  _impeller_coverage =
  stirred_tank_coverage(vessel_punt_height + _liquid_height, _upper_impeller_top);
  _coverage_ratio = stirred_tank_coverage_ratio(_impeller_coverage, impeller_diameter);
  _sparger_room = _impeller_clearance - impeller_height_lower / 2;

  // Whether this liquid column needs two impellers: the spacing band limits the count, in liquid
  // height over IMPELLER diameter. Reported, since the limits come from a convention.
  _liquid_to_bore = _liquid_height / _vessel_bore;
  _count_bounds = stirred_tank_impeller_count_bounds(_liquid_height, impeller_diameter);

  // Set screws hold the impeller to the shaft; the bore is a slip fit. Engagement is the hub wall
  // between the socket and the shaft; reach is whether the screw tip reaches the shaft at all.
  _set_screw_engagement = impeller_hub_radius - impeller_shaft_hole_radius;

  _set_screw_reach =
  impeller_hub_radius - shaft_diameter(_shaft) / 2 - set_screw_length(impeller_set_screw);
  _set_screw_hole = (set_screw_tap_radius(impeller_set_screw) + impeller_set_screw_allow) * 2;

  // ----- culture -----
  // Integrated over the wetted jar profile, from the top of the punt.
  _floor_y = vessel_wall_thickness + vessel_punt_height;
  _culture_volume = vessel_profile_litres(vessel_profile, _floor_y + _liquid_height);
  _vessel_capacity = head_vessel_capacity(vessel_profile, vessel_internal_height);

  // ----- power number -----
  // Po and x come from each registered type: measured (the row has it), correlated (the row has a
  // blade angle and Medek's correlation reports its envelope) or borrowed (from a fallback row).
  // The kind is echoed, since Po is the largest uncertainty in everything below. Medek is evaluated
  // at the off-bottom clearance of the pair for either impeller, as it was for the pair.
  _tank_ratio = _vessel_bore / impeller_diameter;
  _height_ratio = _liquid_height / _vessel_bore;
  _po_kind = [
    for (t = _impeller_types)
      impeller_has_power_number(t) ? "measured" : !is_undef(impeller_blade_angle(t)) ? "correlated" : "borrowed"
  ];

  _medek_departures = [
    for (i = [0, 1]) let (t = _impeller_types[i])
      _po_kind[i] != "correlated" ? [] : stirred_tank_medek_departures(
        impeller_blades(t), _clearance_ratio, _tank_ratio, _height_ratio, impeller_blade_angle(t),
        _baffle_count, stirred_tank_reynolds(impeller_diameter, dc_motor_rated_output_rpm(_motor))
      )
  ];

  _impeller_po = [
    for (i = [0, 1]) let (t = _impeller_types[i])
      _po_kind[i] == "measured" ? impeller_power_number(t)
      : _po_kind[i] == "correlated" ? stirred_tank_medek_power_number(
          impeller_blades(t), _clearance_ratio, _tank_ratio, _height_ratio, impeller_blade_angle(t))
      : impeller_power_number(head_impeller_po_fallback)
  ];
  _impeller_x = [for (t = _impeller_types) impeller_dissipation_factor(t)];

  // From a source where one lists it, from Medek's correlation within its range, undef otherwise.
  _impeller_flow_number = [
    for (i = [0, 1]) let (t = _impeller_types[i])
      !is_undef(impeller_flow_number_listed(t)) ? impeller_flow_number_listed(t)
      : _po_kind[i] == "correlated" ? stirred_tank_medek_flow_number(
          impeller_blades(t), _clearance_ratio, _tank_ratio, _height_ratio, impeller_blade_angle(t))
      : undef
  ];

  // Shaft power of the pair at a given speed. The sum is an upper bound, since a pair spaced under
  // ~1.55 D interacts and draws less; the larger impeller alone is a lower bound. The mean values
  // below use the lower bound and the torque the upper one, as they did for a pair of one type.
  function _pair_power(rpm) = [for (i = [0, 1]) stirred_tank_power(impeller_diameter, rpm, _impeller_po[i])];
  function _pair_power_low(rpm) = max(_pair_power(rpm));
  function _pair_power_high(rpm) = _pair_power(rpm)[0] + _pair_power(rpm)[1];

  _rated_torque = dc_motor_rated_output_torque(_motor); // undef on a motor that publishes none

  // no-load and rated speeds are separate values and either may be unpublished
  _drive_speeds = [
    for (s = [
      ["no-load", dc_motor_no_load_output_rpm(_motor)],
      ["rated", dc_motor_rated_output_rpm(_motor)],
    ]) if (!is_undef(s[1])) s
  ];
  // The drive's speeds and, for a build that ran, the run speed: what the drive and transfer lines report.
  _report_speeds = concat(_drive_speeds, is_undef(_run_rpm) ? [] : [["run", _run_rpm]]);

  // ----- probes -----
  // The thermocouple tip must be in the culture and above the floor. Asserted, because a probe
  // through the floor is not a departure from a guideline but a part that does not fit.
  _tc_port = [for (q = _ports) if (head_port_type(q) == "thermocouple") q];

  // ----- transfer and drive -----
  // Both correlations are used outside the range they were fitted in.
  _kla_band = stirred_tank_kla_power_band();
  _blend_band = stirred_tank_blend_time_volume_band();

  _pv_rated = len(_drive_speeds) == 0 ? undef
    : stirred_tank_mean_dissipation(
      _pair_power_low(_drive_speeds[len(_drive_speeds) - 1][1]),
      _culture_volume
    );

  // Whether the shaft speed can be measured or only commanded.
  _encoder = dc_motor_encoder(_motor);
  _encoder_counts = dc_motor_encoder_counts_per_output_rev(_motor);

  // ----- drive stack -----
  shaft_protrusion = head_shaft_protrusion(lid_flange_height, vessel_internal_height, _build_shaft);

  // The shaft runs in the bearing inner race, so two registered tolerances meet. Reported, since a
  // rotating inner ring should have a transition fit.
  _fit_loosest = bb_bore(shaft_bearing) - shaft_diameter_min(_shaft);
  _fit_tightest = (bb_bore(shaft_bearing) - 0.007) - shaft_diameter_max(_shaft);

  // the height that the motor coupling assembly requires
  motor_mount_height = head_motor_mount_height(lid_flange_height, vessel_internal_height, _build_shaft, _motor);

  // Mount slenderness, height over diameter, calibrated at 2.3. The coupling is rigid, so mount
  // deflection is reacted by the bearings.
  _mount_slenderness = motor_mount_height / _mount_body_d;

  // The hole is blind because the other side of the plug is the culture.
  _insert_floor = head_lid_thickness(lid_flange_height) - insert_hole_length(motor_mount_base_insert);

  // The bearing pocket is the other blind hole in this face, and the deeper of the two.
  _bearing_floor = head_lid_thickness(lid_flange_height) - bb_width(shaft_bearing);

  // The bearing seal ID equals the bearing OD, so it seats at 0% stretch; checked, not assumed.
  _bearing_seal_stretch =
  oring_stretch(oring_inner_diameter(bearing_oring), bb_diameter(shaft_bearing));

  // The screw circle and the pocket are chosen independently. Measured to the seal groove, which
  // is wider than the pocket.
  _insert_to_bearing =
  head_motor_mount_screw_radius(_mount_body_d) - insert_outer_d(motor_mount_base_insert) / 2 - head_bearing_gland_diameter() / 2;

  // ----- baffles -----
  lid_thickness = head_lid_thickness(lid_flange_height);
  port_circle_radius = head_port_circle_radius(vessel_opening_diameter);
  baffle_max_length = head_baffle_max_length(vessel, lid_flange_height, _ring);
  _baffle_length = head_baffle_length(vessel, lid_flange_height, _ring);
  _baffle_segments = head_baffle_segments(vessel, lid_flange_height, _ring);
  _baffle_joint_at = [for (j = [1:1:_baffle_segments - 1]) j * _baffle_length / _baffle_segments];
  _baffle_width = head_baffle_width(vessel_opening_diameter, impeller_diameter, _baffle_lean_at_lower, _ring);

  // Oldshue sizes baffling by total projected area. The width is constrained, so the remaining
  // variables are the count and how much of the plate is below the liquid surface.
  _baffle_freeboard =
  head_punt_top_depth(lid_flange_height, vessel_internal_height) - _liquid_height - lid_thickness;
  _baffle_wetted = stirred_tank_baffle_wetted_length(_baffle_length, _baffle_freeboard, _liquid_height);

  _baffle_area_ratio =
  stirred_tank_baffle_area_ratio(_vessel_bore, _liquid_height, len(_baffle_at), _baffle_width, _baffle_wetted);

  // Both variables, with values; an equally spaced baffle count must divide the port count.
  _next_baffle_count = [for (n = [len(_baffle_at) + 1:_n]) if (_n % n == 0) n];

  _baffle_ratio_at_depth = stirred_tank_baffle_area_ratio(
    _vessel_bore, _liquid_height, len(_baffle_at), _baffle_width,
    stirred_tank_baffle_wetted_length(baffle_max_length, _baffle_freeboard, _liquid_height));

  // Plate behaviour under load: whether it still blocks the swirl, and whether its natural
  // frequency is excited by the drive. The worst case is the no-load speed.
  _baffle_rpm = max([for (s = _drive_speeds) s[1]]);

  _baffle_torque = stirred_tank_torque(_pair_power_high(_baffle_rpm), _baffle_rpm);

  _baffle_load = stirred_tank_baffle_load(_baffle_torque, len(_baffle_at), port_circle_radius);

  // ----- the wall cage -----
  // In the floor datum frame, as for the draft tube: heights above the lowest point of the floor.
  _cage_bore = _vessel_bore / 2;
  _cage_mouth = vessel_opening_diameter / 2;
  _cage_ri = baffle_cage_hoop_inner(_cage_mouth);
  _cage_ro = baffle_cage_hoop_outer(_cage_mouth);
  _cage_out = baffle_cage_outer_edge(_cage_bore);
  _cage_in = baffle_cage_inner_edge(_cage_bore);
  _cage_width = baffle_cage_width(_cage_bore);
  _cage_pad = baffle_cage_pad_proud(_cage_bore);
  _cage_travel = baffle_cage_travel(_cage_bore, _cage_mouth);
  _cage_gap = _wall ? head_wall_gap(_ports, wall_baffle_at) : undef;
  _cage_surface = vessel_punt_height + _liquid_height;
  _cage_top = _cage_surface + wall_baffle_surface_clearance;
  _cage_bottom = head_floor_rise(vessel, _cage_ri, _cage_ro) + wall_baffle_floor_clearance;
  // the footing lifts the slid-in bars, including detents, clear of the floor rising under them
  _cage_tip_in = baffle_cage_bar_tip(_cage_mouth) - _cage_travel;
  _cage_foot = max(
    0,
    head_floor_rise(vessel, max(0, _cage_tip_in), _cage_ri) + wall_baffle_bar_floor_clearance
    - baffle_cage_bar_low(_cage_bottom, 0)
  );
  _cage_blade_top = baffle_cage_blade_top(_cage_top);
  _cage_blade_bottom = baffle_cage_blade_bottom(_cage_bottom, _cage_foot);
  _cage_wetted = min(_cage_surface - _cage_blade_bottom, _liquid_height);
  _cage_area_ratio = stirred_tank_baffle_area_ratio(_vessel_bore, _liquid_height, len(wall_baffle_at), _cage_width, _cage_wetted);
  // the arm engages the air inlet riser, the tube the sparger hangs from
  _cage_key_i = [for (i = [0:_n - 1]) if (head_port_function(_ports[i]) == "air_in") i];
  _cage_key = len(_cage_key_i) == 0 ? undef : [_cage_key_i[0] * 360 / _n, port_circle_radius, steel_tube_od(sparge_riser_tube)];
  // parts hanging inside the hoops, apart from the probes: the tubes and the thermocouple sheath
  _cage_hardware = port_circle_radius + max(concat(
    [steel_tube_od(sparge_riser_tube) / 2],
    [for (p = _ports) if (head_port_type(p) == "thermocouple") thermocouple_probe_tip_dia(head_port_probe(p)) / 2]
  ));
  _cage_probe_at = [for (i = [0:_n - 1]) if (head_port_type(_ports[i]) == "probe") i * 360 / _n];
  _cage_raw = head_ports_for(vessel_opening_diameter);
  _cage_moved = [for (i = [0:_n - 1]) if (_wall && head_port_function(_ports[i]) != head_port_function(_cage_raw[i]) && head_port_type(_ports[i]) != "blank") str(head_port_function(_ports[i]), " to ", i * 360 / _n)];
  _cage_blanks = [for (i = [0:_n - 1]) if (head_port_type(_ports[i]) == "blank") i * 360 / _n];
  // the pads, which should sit in the straight part of the bore
  _cage_pad_zones = [
    [_cage_blade_top - baffle_cage_pad_from_top() - baffle_cage_pad_height() - _cage_pad, _cage_blade_top - baffle_cage_pad_from_top() + _cage_pad],
    [_cage_blade_bottom + baffle_cage_pad_from_bottom() - _cage_pad, _cage_blade_bottom + baffle_cage_pad_from_bottom() + baffle_cage_pad_height() + _cage_pad],
  ];
  _cage_load = stirred_tank_baffle_load(_baffle_torque, len(wall_baffle_at), (_cage_in + _cage_out) / 2);
  _cage_key_load = _baffle_torque / (port_circle_radius / 1000);

  _baffle_solid_deflection = stirred_tank_baffle_deflection(
    _baffle_load, _baffle_length, _baffle_freeboard, _baffle_width, baffle_thickness, baffle_modulus);

  // The plate is printed split, so the joints are included in the main deflection figure.
  _baffle_joint_depth = bayonet_baffle_joint_depth(
    baffle_thickness, baffle_joint_lip, baffle_joint_neck, baffle_joint_flare);

  _baffle_joint_each = [
    for (j = _baffle_joint_at)
      stirred_tank_baffle_joint_deflection(
        _baffle_load, _baffle_length, _baffle_freeboard, _baffle_width, baffle_thickness,
        baffle_modulus, j, baffle_joint_neck, _baffle_joint_depth)
  ];

  _baffle_joint_deflection =
    len(_baffle_joint_each) == 0 ? 0 : _baffle_joint_each * [for (d = _baffle_joint_each) 1];

  _baffle_deflection = _baffle_solid_deflection + _baffle_joint_deflection;

  _baffle_frequency = stirred_tank_baffle_frequency(
    _baffle_length, _baffle_width, baffle_thickness, baffle_modulus, baffle_density);

  // The height limit only applies when the count is derived; a fixed count that exceeds it is
  // reported.
  _baffle_piece_height =
    _baffle_length / _baffle_segments
    + bayonet_baffle_stack_height(head_interface_for("baffle", 0), lid_thickness);

  // The plate hangs from a coupling with its own fit allowance, so it can lean. What matters is
  // the lean at the impellers, which the width already allows for (head_baffle_lean()).
  _baffle_gap = port_circle_radius - _baffle_width / 2 - head_impeller_swept_radius(impeller_diameter);

  // The speeds at which the plate mode is crossed. A DC motor passes through every frequency below
  // its maximum, so the plate is judged on whether a crossing falls inside the operating range.
  _drive_rpm_lo = min([for (s = _drive_speeds) s[1]]);

  _baffle_crossings = [
    ["the shaft", stirred_tank_critical_speed(_baffle_frequency, 1)],
    for (t = _impeller_types)
      [str(impeller_name(t), " blade passing"), stirred_tank_critical_speed(_baffle_frequency, impeller_blades(t))],
  ];

  _baffle_crossings_in_band =
    [for (c = _baffle_crossings) if (c[1] >= _drive_rpm_lo && c[1] <= _baffle_rpm) c];

  // How far the nearest crossing is outside the operating range.
  _baffle_crossing_clearance = min([
    for (c = _baffle_crossings)
      c[1] < _drive_rpm_lo
        ? (_drive_rpm_lo - c[1]) / _drive_rpm_lo
        : c[1] > _baffle_rpm ? (c[1] - _baffle_rpm) / _baffle_rpm : 0
  ]);

  // ----- sparger -----
  _sparge_feed_angle = head_sparge_feed_port(vessel_opening_diameter) * 360 / _n;
  _sparge_support_ports = head_sparge_support_ports(vessel_opening_diameter, _condenser);
  _sparge_support_angles = [for (i = _sparge_support_ports) i * 360 / _n];

  // A support tube is cut from the same stock as the riser, so any port carrying one must pass it.
  _support_bores = [for (i = _sparge_support_ports) head_port_bore_radius(_ports[i])];

  // Reported before it is drawn.
  _sparge_ring_radius = head_sparge_ring_radius(vessel_opening_diameter, _ring_cap);
  _sparge_ring_diameter = _sparge_ring_radius * 2;
  _sparge_ring_ratio = stirred_tank_sparge_ring_ratio(_sparge_ring_diameter, impeller_diameter);
  _sparge_baffle_gap = head_ring_baffle_gap(vessel_opening_diameter, impeller_diameter, _baffle_lean_at_lower, _ring_cap);
  _sparge_mouth_gap = head_ring_mouth_gap(vessel_opening_diameter, impeller_diameter, _ring_cap);
  _sparge_radii = head_sparge_radii(vessel_opening_diameter, _ring_cap);
  _sparge_holes = head_sparge_holes(vessel_opening_diameter, _ring_cap);
  _sparge_flow = stirred_tank_gas_flow(_design_vvm, _culture_volume);
  _sparge_velocity = stirred_tank_orifice_velocity(_sparge_flow, sparge_hole_count, sparge_hole_diameter);

  // The arm: from the inlet riser in toward the shaft, holes facing down under the lower impeller.
  _cap_z = head_sparge_cap_z(impeller_diameter);
  _cap_reach = head_sparge_cap_reach(vessel_opening_diameter, shaft_diameter(_shaft));
  _cap_holes = head_sparge_cap_holes(_cap_reach);
  _cap_velocity = stirred_tank_orifice_velocity(_sparge_flow, _cap_holes, sparge_hole_diameter);
  // The loop: the arm riser and height, bent into a C around the shaft, with ring-style holes.
  _loop_velocity = stirred_tank_orifice_velocity(_sparge_flow, sparge_loop_hole_count, sparge_hole_diameter);
  _sparge_loop_bounds = head_sparge_loop_bounds(vessel_opening_diameter, lid_flange_height, vessel_internal_height, vessel_punt_height, impeller_diameter, _baffles);
  _sparge_loop_radius = head_sparge_loop_radius(vessel_opening_diameter, lid_flange_height, vessel_internal_height, vessel_punt_height, impeller_diameter, _baffles);
  _sparge_loop_ratio = stirred_tank_sparge_ring_ratio(2 * _sparge_loop_radius, impeller_diameter);
  _sparge_loop_lean = head_baffle_lean_at(lid_flange_height, vessel_internal_height, vessel_punt_height, _cap_z);
  _sparge_loop_riser_lean = head_riser_lean_at(lid_flange_height, vessel_internal_height, vessel_punt_height, _cap_z);
  // The boss around the socket of a sparger that hangs from its riser alone (arm or loop), and how
  // far its screw grips the riser through it.
  _sparge_cap_boss = sparge_feed_bore + 2 * sparge_cap_boss_wall;
  _sparge_feed_depth = _ring ? sparge_socket_depth : sparge_hung_socket_depth;
  _sparge_feed_bottom = steel_tube_od(sparge_riser_tube) - sparge_socket_press;
  _cap_bite = set_screw_length(sparge_plug_screw) - sparge_cap_boss_wall;
  assert(
    _ring || _cap_bite > 0,
    str("A ", set_screw_length(sparge_plug_screw), " mm screw does not reach through the ", _sparger_noun, "'s ", sparge_cap_boss_wall, " mm boss wall.")
  );
  // height above the floor where the gas exits, and its velocity, for the ring, loop or arm
  _sparge_height = _ring ? _sparge_ring_height : _cap_z;
  _sparge_hole_velocity = _ring ? _sparge_velocity : _loop ? _loop_velocity : _cap_velocity;

  // ----- collisions between parts hanging from the lid and parts in the vessel -----
  //
  // The immersion asserts check depth; a leaning probe can be at the right depth and still hit
  // the blades. This is a 2D check because the obstacles are axisymmetric; see utils/meridian.scad.
  _floor_z = -head_floor_depth(lid_flange_height, vessel_internal_height, vessel_punt_height);

  // The stir bar lies on the punt plateau and sweeps a disc of radius half its length; the
  // impellers apply only to the shaft drive.
  _punt_top_z = -head_punt_top_depth(lid_flange_height, vessel_internal_height);
  _obstacles = concat(
    head_reach_obstacles(
      vessel_opening_diameter, lid_flange_height, vessel_internal_height, vessel_punt_height, impeller_diameter, _sparger,
      _loop ? _cap_z : _sparge_ring_height, _loop ? _sparge_loop_radius : _sparge_ring_radius, drive=_drive
    ),
    !_magnetic ? [] : [[
      "stir bar",
      [0, stir_bar_length(_stir_bar) / 2, _punt_top_z, _punt_top_z + stir_bar_diameter(_stir_bar)],
    ]],
    _tube_obstacle
  );

  _hanging = concat(
    [
      for (i = [0:_n - 1])
        if (head_port_type(_ports[i]) == "probe")
          each let (
            _runs = head_probe_runs(head_port_probe(_ports[i]), vessel_opening_diameter, lid_flange_height, head_probe_tilt(_ports[i], _do_tilt))
          )
            [
              [str(head_port_function(_ports[i]), "'s collet"), _runs[0]],
              [str(head_port_function(_ports[i]), "'s tip"), _runs[1]],
            ]
    ],
    len(_tc_port) == 0
      ? []
      : [[
        "the thermocouple",
        head_thermocouple_run(head_port_probe(_tc_port[0]), head_port_interface(_tc_port[0]),
                              vessel_opening_diameter, lid_flange_height),
      ]]
  );

  // ----- flow past the DO probe, and its position relative to the gas -----
  //
  // The probe is galvanic and consumes the oxygen it measures. Atlas specify a flow, but a tank
  // only provides a velocity, so 60 mL/min is spread over the sensing face of the probe.
  _do_probe = [
    for (q = _ports) if (head_port_type(q) == "probe" && head_port_function(q) == "do_probe") q
  ];

  // ----- risers -----
  // Length the riser has to span. There are two datums: the feed socket sits on the elbow of the
  // part it feeds, and a support socket on the top face of the ring section. Without the ring the
  // supports are plain tubes that end where the ring would have held them.
  _sparge_ring_top_z =
  -head_floor_depth(lid_flange_height, vessel_internal_height, vessel_punt_height)
  + _sparge_ring_height;

  _sparge_socket_top_feed =
  -head_floor_depth(lid_flange_height, vessel_internal_height, vessel_punt_height) + _sparge_height
  + sparger_socket_top(sparge_tube(), sparge_tube_facets, _sparge_feed_depth, "feed");

  _sparge_socket_top = _sparge_ring_top_z
  + sparger_socket_top(sparge_tube(), sparge_tube_facets, sparge_socket_depth, "support");

  // From inside its socket to above the port flange.
  _sparge_port_top = bayonet_flange_height(head_interface_for("tube", steel_tube_od(sparge_riser_tube) / 2));

  _sparge_riser_length =
    _sparge_port_top + sparge_riser_proud - (_sparge_socket_top - sparge_socket_depth);

  _sparge_feed_length =
    _sparge_port_top + sparge_riser_proud - (_sparge_socket_top_feed - _sparge_feed_depth);

  _sparge_submergence = vessel_punt_height + _liquid_height - _sparge_height;

  // The ring supports, as cantilevers over the free span between the underside of the lid and the
  // socket. Reported, because the force the flow puts on the ring is not known. The support span is
  // longer and softer, so that is the one reported.
  _riser_I = steel_tube_second_moment(sparge_riser_tube);
  _riser_free = -lid_thickness - _sparge_socket_top;
  _riser_k = 3 * steel_tube_modulus() * _riser_I / pow(_riser_free, 3);
  _feed_free = -lid_thickness - _sparge_socket_top_feed;
  _feed_k = 3 * steel_tube_modulus() * _riser_I / pow(_feed_free, 3);
  // A part hung from the feed riser alone is loaded at its tube, not at the top of the socket. The
  // socket and elbow are a rigid lever below the end of the riser, so the part moves by the riser
  // end deflection plus the end slope times that lever.
  _hung_lever = sparger_socket_top(sparge_tube(), sparge_tube_facets, _sparge_feed_depth, "feed");
  _hung_k = 3 * steel_tube_modulus() * _riser_I
    / (pow(_feed_free, 3) + 3 * _hung_lever * pow(_feed_free, 2) + 3 * pow(_hung_lever, 2) * _feed_free);

  // Where to drill the vent in a support tube: above the liquid and below the inner face of the
  // lid, measured from the top end of the tube. Closer to the lid is better, since foam reaches the
  // lowest hole first.
  _riser_top_z = _sparge_port_top + sparge_riser_proud;

  _liquid_surface_z =
  -head_floor_depth(lid_flange_height, vessel_internal_height, vessel_punt_height)
  + vessel_punt_height + _liquid_height;

  // Only the ring rests on the tubes in the other ports, so only for the ring are they cut to the
  // sockets and capped. With a loop or arm a dosing tube supports nothing, and ends open where the
  // agitator draws the dose in: at the centre of the upper impeller, where impellers are drawn. A
  // magnetic build has no impeller there but uses the same height, just as its arm takes its
  // height from the impellers of a stirred build. The air_out tube, where there is one, vents the
  // headspace and keeps the support length and drilled slot.
  _dose_bottom_z = _floor_z + _impeller_clearance + impeller_spacing;
  _dose_length = _riser_top_z - _dose_bottom_z;
  // each tube except the feed: [port, angle, length, open at its bottom end]
  _sparge_others = [
    for (i = _sparge_support_ports)
      let (_dose = !_ring && head_port_function(_ports[i]) != "air_out")
        [i, i * 360 / _n, _dose ? _dose_length : _sparge_riser_length, _dose]
  ];
  _dose_open_n = len([for (t = _sparge_others) if (t[3]) 1]);
  _vent_tube = !_ring && _dose_open_n < len(_sparge_others);

  // The port o-ring is chosen by its ID, which matches the tube OD; this compares the two
  // registered rows.
  _riser_seal_stretch = oring_stretch(
    oring_inner_diameter(tube_port_riser_oring), steel_tube_od(sparge_riser_tube)
  );

  // From the gland the port actually cuts, against the tube it seals on.
  _riser_seal_squeeze =
    oring_rod_gland_squeeze(steel_tube_od(sparge_riser_tube), 2 * bayonet_bore_gland_radius(tube_port_riser_oring),
                  oring_cross_section(tube_port_riser_oring));

  _riser_port_bore =
    head_port_bore_radius(head_ports_for(vessel_opening_diameter)[head_sparge_feed_port(vessel_opening_diameter)]) * 2;

  // ----- dosing -----
  // The dosing line pushes over the protruding end of the riser, so the fit is the pump tube ID
  // against the riser OD, and the interference provides the grip. Empty on a lid with no dosing
  // port.
  _dosing_ports = [
    for (i = [0:_n - 1])
      if (len([for (f = dosing_pump_functions) if (head_port_function(_ports[i]) == f) 1]) > 0) i
  ];
  _dosing_tube_id = peri_pump_tube_inner_diameter(head_dosing_pump);
  _riser_od = steel_tube_od(sparge_riser_tube);

  // The sampler dip tube is the riser of its port. It ends open at mid-depth in the culture, where
  // it draws from, and its top end stops inside the sampler base, under the clear tube.
  _sampler_at = [for (i = [0:_n - 1]) if (head_port_type(_ports[i]) == "sampler") i];
  _sampler_i = len(_sampler_at) == 0 ? undef : _sampler_at[0];
  _sampler = !is_undef(_sampler_i);
  // [panel, face_z, riser_top_z, clear_tube_cut], read once; see sampler_figures().
  _sampler_fig = _sampler ? sampler_figures() : undef;
  _sampler_riser_cut = !_sampler ? 0 : _sampler_fig[2] - (_liquid_surface_z - _liquid_height / 2);

  // Bought as stock and cut to length, so the purchase list needs the stock length and cut list.
  _humidifier_cut = sparge_humidifier ? head_humidifier_dip_length() + head_humidifier_outlet_length() : 0;
  _riser_total = _sparge_feed_length + _dose_open_n * _dose_length
  + (len(_sparge_others) - _dose_open_n) * _sparge_riser_length + _sampler_riser_cut + _humidifier_cut;
  _riser_stock = steel_tube_stock_for(_riser_total, 1);

  // ----- gas supply -----
  //
  // Pump performance against this vessel, the drop a throttle must add, and which flow meter fits.
  _gas_vessel_pressure = _sparge_submergence / 1000 * stirred_tank_medium_density() * 9.81
  + stirred_tank_capillary_pressure(sparge_hole_diameter);
  _gas_band = [sparge_vvm_band[0] * _culture_volume, sparge_vvm_band[1] * _culture_volume];

  // Line losses at the design flow, for the echo; head_gas_line_pressure() gives the total.
  _gas_filter_drop = gas_filter_pressure_drop(_gas_band[1], gas_filter_drop_slope(sparge_inlet_filter));

  _gas_riser_drop = gas_tube_pressure_drop(
    _gas_band[1], steel_tube_id(sparge_riser_tube), _sparge_feed_length);

  _gas_check_valve_drop = check_valve_cracking(sparge_check_valve)
    + gas_valve_pressure_drop(_gas_band[1], check_valve_cv(sparge_check_valve), _gas_vessel_pressure);

  _gas_humidifier_drop = head_gas_humidifier_pressure(_gas_band[1]);

  // The vent slot is hand-cut anywhere between the underside of the lid and the liquid surface, so
  // the tube drop above it is calculated for the longest case.
  _vent_run = [_riser_top_z + lid_thickness, _riser_top_z - _liquid_surface_z];
  _gas_vent_length = max(_vent_run);

  _gas_back_pressure =
    head_gas_line_pressure(_gas_band[1], _gas_vessel_pressure, _sparge_feed_length, _gas_vent_length, _condenser);

  _gas_outlet_drop = head_gas_exhaust_pressure(_gas_band[1], _gas_vent_length, _condenser);

  _gas_free_flow = air_pump_free_flow_min(head_air_pump);
  _gas_dead_head = air_pump_dead_head(head_air_pump);

  // Line pressure at both ends of the flow range, to find the pump operating point.
  _gas_line = gas_line_secant(
    _gas_band[0], head_gas_line_pressure(_gas_band[0], _gas_vessel_pressure, _sparge_feed_length, _gas_vent_length, _condenser),
    _gas_band[1], _gas_back_pressure);

  _gas_ceiling_flow = gas_operating_flow(_gas_free_flow, _gas_dead_head, _gas_line);

  // Pressure budget for an exhaust filter, of which there is currently none.
  _gas_outlet_budget =
    gas_filter_slope_budget(_gas_free_flow, _gas_dead_head, _gas_line, _gas_band[1]);

  // Exhaust pressure drop before any filter. The vent slot is hand-cut, and an orifice that comes
  // out too small costs a lot of pressure. Both drops come out of the throttle headroom.
  _vent_bore = steel_tube_id(sparge_riser_tube);
  _vent_bore_area = PI / 4 * pow(_vent_bore, 2);
  _vent_budget_pa = _gas_outlet_budget * _gas_band[1] * 1000;

  _vent_slot_drop =
    stirred_tank_orifice_pressure(stirred_tank_orifice_velocity(_gas_band[1] / 60000, 1, _vent_bore));

  _vent_tube_drop = [for (l = _vent_run) gas_tube_pressure_drop(_gas_band[1], _vent_bore, l)];
  _vent_min_area = stirred_tank_orifice_area(_gas_band[1] / 60000, _vent_budget_pa) * 1e6;
  _vent_min_diameter = sqrt(4 * _vent_min_area / PI);

  // The throttle as a part, only where a valve is needed: a negative drop gives a nan Cv.
  _gas_throttle_drop =
    gas_throttle_pressure(_gas_free_flow, _gas_dead_head, _gas_band[1], _gas_back_pressure);

  // Oldshue p.228: an axial impeller needs 8-10x the gas stream power to keep its flow pattern, a
  // radial one 3x. Each impeller is checked against the whole gas stream at each drive speed. The
  // limit scales as N^3, so each impeller also has a minimum speed that still handles the design
  // rate.
  _gas_ceilings = [
    for (s = _drive_speeds) [
      for (i = [0, 1])
        stirred_tank_gas_flow_ceiling(_pair_power(s[1])[i], impeller_pumping(_impeller_types[i]), _liquid_height)
    ]
  ];
  _gas_hold_rpm = len(_drive_speeds) == 0 ? undef
    : [for (i = [0, 1]) _drive_speeds[0][1] * pow(_sparge_flow / _gas_ceilings[0][i], 1 / 3)];

  // ----- port spacing -----
  // Whether that many ports clear each other on the circle; the worst adjacent pair of flanges
  // decides.
  _port_gap = min([
    for (i = [0:_n - 1])
      2 * port_circle_radius * sin(180 / _n)
      - bayonet_flange_radius(head_port_interface(_ports[i]))
      - bayonet_flange_radius(head_port_interface(_ports[(i + 1) % _n]))
  ]);

  _bore_gap = min([
    for (i = [0:_n - 1])
      2 * port_circle_radius * sin(180 / _n)
      - bayonet_port_hole_radius(head_port_interface(_ports[i]))
      - bayonet_port_hole_radius(head_port_interface(_ports[(i + 1) % _n]))
  ]);

  // The interfaces this lid uses, reported because they are derived.
  _iface_names = [for (p = _ports) bayonet_name(head_port_interface(p))];
  _uniform = len([for (nm = _iface_names) if (nm != _iface_names[0]) nm]) == 0;

  // The motor mount is on the same face as the flanges, so the ports must clear it on the inside.
  _mount_to_ports = port_circle_radius - bayonet_flange_radius(head_widest_interface(_ports)) - _mount_body_d / 2;

  // The spare clearance above that minimum, expressed as a possible eccentric offset. This build
  // does not use it, since Karcz's correlation is for an unbaffled tank. Reported, never warned on.
  _eccentricity_room = max(0, _mount_to_ports - lid_holes_offset);
  _eccentricity_ratio = _eccentricity_room / _vessel_bore;

  _karcz_departures = stirred_tank_eccentric_departures(
    _impeller_ratio, _liquid_to_bore, _culture_volume,
    stirred_tank_reynolds(impeller_diameter, dc_motor_rated_output_rpm(_motor)),
    _eccentricity_ratio, _baffle_count, impeller_to_render == "both", false
  );

  // The joint posts are bored through the flange, and the assembly sets where its edge falls
  _post_reach = max([for (p = post_pts) norm(p)]) + post_hole_diameter / 2;

  // --- lid seal ---
  _gasket_ir = head_gasket_inner_radius(vessel_opening_diameter, lip_arc_radius);
  _gasket_or = head_gasket_outer_radius(vessel_opening_diameter, vessel_wall_thickness, lip_arc_radius);
  _groove_r = head_plug_oring_groove_radius(vessel_opening_diameter, _build_plug_oring);
  _groove_w = head_plug_groove_width(vessel_opening_diameter, _build_plug_oring);

  _gasket_w = head_gasket_width(vessel_wall_thickness, lip_arc_radius);
  _lip_band = head_lip_contact_width(vessel_wall_thickness, lip_arc_radius, _gasket_sheet);
  _gasket_rim = head_gasket_rim_width(vessel_wall_thickness);
  _gasket_force = head_gasket_seating_force(vessel_opening_diameter, vessel_wall_thickness, _gasket_sheet, lip_arc_radius);

  // The installed ring ID is the groove diameter; with no ring selected the groove is reported
  // for the largest registered cross-section.
  _plug_ring = head_plug_oring_selected(vessel_opening_diameter, _build_plug_oring);
  _plug_cord_nominal = max([for (r = orings) oring_cross_section(r)]);
  _ring_id =
  is_undef(_plug_ring)
    ? vessel_opening_diameter - 2 * oring_gland_depth(_plug_cord_nominal, lid_plug_oring_squeeze)
    : _groove_r * 2;

  _plug_stretch =
  is_undef(_plug_ring) ? undef : oring_stretch(oring_inner_diameter(_plug_ring), _ring_id);

  _plug_fill = oring_gland_fill(
    oring_cross_section(_plug_ring),
    _groove_w,
    oring_gland_depth(oring_cross_section(_plug_ring), lid_plug_oring_squeeze)
  );

  // how much of the cross-section the groove holds, which checks against the ring rolling out
  _plug_containment = oring_containment(
    oring_cross_section(_plug_ring),
    head_lid_plug_diameter(vessel_opening_diameter) / 2 - _groove_r
  );

  // ----- keying -----
  // A port carrying an orientation is only as true as its coupling is keyed.
  _oriented_at = [for (i = [0:_n - 1]) if (head_port_is_oriented(head_port_type(_ports[i]))) i];

  _unkeyed_at = [
    for (i = _oriented_at) if (!bayonet_is_keyed(head_port_interface(_ports[i]))) i,
  ];

  // By comprehension, since an assert's message is evaluated whether or not it fires.
  _unkeyed_detail = [
    for (i = _unkeyed_at) str(
      head_port_function(_ports[i]), " on ", bayonet_name(head_port_interface(_ports[i])),
      " (", bayonet_seating_count(head_port_interface(_ports[i])), " seatings, ",
      360 / bayonet_seating_count(head_port_interface(_ports[i])), " deg apart)"
    ),
  ];

  // The joint holding the mount down: inserts in the lid, screws through the mount flange. The
  // screw head sits on the counterbore floor partway down that flange. The blank flange is as
  // thick as that grip length, so one screw fits both.
  _joint_grip = motor_mount_base_screw_grip(motor_mount_wall_thickness);

  // ===== checks and reports =====

  assert(
    !is_undef(_ports),
    str(
      "No registered port set fits a ", vessel_opening_diameter, " mm mouth. The full twelve wants ",
      "142 mm and the reduced six wants 77.6 - see docs/ports-layout.md."
    )
  );

  assert(
    _shaft_drive || _magnetic || head_gas_driven(_drive),
    str("The drive is \"", _drive, "\"; it is shaft, magnetic, none or airlift.")
  );

  assert(
    _lid_center == "bearing" || _lid_center == "plain",
    str("The lid's centre is \"", _lid_center, "\"; it is bearing or plain.")
  );

  assert(
    !_shaft_drive || _seated,
    "The shaft drive runs in the bearing pocket, so its lid's centre is bearing, not plain."
  );

  // ----- airlift -----
  if (_airlift) {
    _bore = vessel_outer_diameter - 2 * vessel_wall_thickness;
    _ar = head_draft_tube_riser_area(_tube_inner);
    _ad = head_draft_tube_downcomer_area(_tube_inner, _bore);
    _mouth_gap = vessel_opening_diameter / 2 - _tube_outer;

    assert(
      _mouth_gap >= sparge_ring_clearance,
      str(
        "A ", 2 * _tube_outer, " mm draft tube, round everything hanging inside it, does not pass the ",
        vessel_opening_diameter, " mm mouth with ", sparge_ring_clearance, " mm to spare."
      )
    );

    assert(_tube_top > _tube_bottom, str("The draft tube has no length: ", _tube_bottom, " to ", _tube_top, " mm off the floor."));

    assert(
      _tube_top - _tube_bottom >= draft_tube_span_min * _liquid_height,
      str(
        "The draft tube is ", _tube_top - _tube_bottom, " mm long in ", _liquid_height, " mm of culture, ",
        (_tube_top - _tube_bottom) / _liquid_height, " of it against draft_tube_span_min ", draft_tube_span_min,
        "; the feet the equal-area gap stands it on leave too short a loop on this jar."
      )
    );

    // The tube is sized around what hangs inside it, and baffles are not included.
    assert(!_has_baffles, "The airlift's draft tube stands where this jar's baffles hang; an airlift wants a lid without them.");

    echo(str(
      "draft tube: ", 2 * _tube_inner, " mm bore, ", 2 * _tube_outer, " mm outside, ", _tube_top - _tube_bottom,
      " mm long from ", _tube_bottom, " to ", _tube_top, " mm off the floor, on ", draft_tube_feet, " feet of ",
      _tube_gap, " mm; ", _mouth_gap, " mm each side through the mouth, and the ring inside it keeps ",
      sparge_ring_clearance, " mm to its wall, so it shifts up to ", _tube_play, " mm"
    ));
    echo(str(
      "draft tube areas: riser ", _ar, " mm2 inside, downcomer ", _ad, " mm2 outside, Ad/Ar ", _ad / _ar,
      "; the ", _tube_gap, " mm gaps under and over it give the turning flow the downcomer's own area, K_B ",
      head_draft_tube_bottom_loss(_ad, 2 * PI * _tube_inner * _tube_gap)
    ));
    // Chisti's circulation model is not used: it was fitted on loops 1.36 m tall or more.
    echo(str(
      "draft tube gas: ", _sparge_flow / (_ar * 1e-6) * 1000, " mm/s superficial in the riser at ",
      _design_vvm, " vvm"
    ));
  }

  // ----- magnetic drive -----
  // The bar sits on the plateau and must miss anything else that reaches the floor. The magnets
  // and the gap through the glass belong to the frame, which holds the fan.
  if (_magnetic) {
    assert(
      !is_undef(_stir_bar),
      "No stir bar is named for the magnetic drive. See scad/purchased/stir_bars.scad."
    );

    _bar_reach = stir_bar_length(_stir_bar) / 2;
    _bar_plateau = vessel_punt_width(vessel) / 2;
    _ring_inner = _sparge_ring_radius - sparge_tube_extent() / 2;
    _baffle_inner = port_circle_radius - _baffle_width / 2;

    _arm_over_bar = _cap_z - sparge_tube_extent() / 2 - stir_bar_diameter(_stir_bar);

    echo(str(
      "stir bar: ", stir_bar_name(_stir_bar), " centred on the ", _bar_plateau * 2, " mm punt plateau, ",
      _bar_reach > _bar_plateau ? str("overhanging it by ", _bar_reach - _bar_plateau, " mm each end") : "wholly on it",
      "; sweeps r ", _bar_reach,
      _ring ? str(" where the sparge ring starts at r ", _ring_inner) : str(" under the sparge ", _sparger_noun, ", ", _arm_over_bar, " mm over it"),
      _has_baffles ? str(" and the baffles at r ", _baffle_inner) : "",
      "; the sparger is still placed on the shaft drive's impeller"
    ));

    assert(
      !_ring || _bar_reach < _ring_inner,
      str("A ", stir_bar_length(_stir_bar), " mm stir bar sweeps into the sparge ring at r ", _ring_inner, ".")
    );

    assert(
      // the loop is a C around the bar, so it is clear when it is outside the sweep at any height
      _ring || _loop && _bar_reach < _sparge_loop_radius - sparge_tube_extent() / 2 || _arm_over_bar > 0,
      str("The sparge ", _sparger_noun, " hangs ", -_arm_over_bar, " mm into the stir bar's sweep.")
    );

    assert(
      !_has_baffles || _bar_reach < _baffle_inner,
      str("A ", stir_bar_length(_stir_bar), " mm stir bar sweeps into the baffles at r ", _baffle_inner, ".")
    );
  }

  echo(
    _airlift ? "DO probe lean: none, hanging straight inside the draft tube"
    : str(
      "DO probe lean: ", _do_tilt, " deg of a ", _build_do_tilt_max, " deg ceiling",
      _do_tilt < _build_do_tilt_max ? str(", capped ", _build_do_tilt_max - _do_tilt, " deg short by the jar's internals") : ""
    )
  );

  if (_shaft_drive) {
    if (_ring)
    echo(
      is_undef(_feasible)
        ? str("vessel fit: no mouth is feasible for a ", impeller_diameter, " mm impeller at these allowances")
        : str(
          "vessel fit: a ", impeller_diameter, " mm impeller is feasible in mouths ", _feasible[0], " to ",
          // an upper bound at the search limit is the end of the search range, not a constraint
          _feasible[1] >= head_feasible_mouth_sweep()[1] ? "unbounded" : str(_feasible[1], " mm"),
          "; this jar's is ", vessel_opening_diameter
        )
    );

    echo(str(
      "impeller: ", impeller_diameter, " mm in a ", _vessel_bore, " mm bore, D/T ", _impeller_ratio,
      " (band ", _ratio_band[0], "-", _ratio_band[1], ", axial ", _ratio_band_axial[0], "-",
      _ratio_band_axial[1], "); spacing ", head_impeller_spacing_factor(), " D (band ", _spacing_band[0],
      "-", _spacing_band[1], ")"
    ));

    // The layout compared with the lower impeller standard; each parameter set is a departure.
    let (_std = head_layout_type()[7]) {
      echo(str(
        "impeller layout: ", impeller_name(head_layout_type()),
        is_undef(_std)
          ? " has no standard layout; the knobs set it"
          : str("'s standard is D/T ", _std[0], ", the lower ", _std[1], " T off the floor and the pair ", _std[2], " T apart")
      ));
      for (
        k = [
          ["D/T", head_raw_bore_ratio(), 0, ""],
          ["the lower impeller's clearance", is_undef(impeller_clearance_factor) ? undef : impeller_clearance_factor * head_impeller_bore_ratio(), 1, " T"],
          ["the pair's spacing", is_undef(impeller_spacing_factor) ? undef : impeller_spacing_factor * head_impeller_bore_ratio(), 2, " T"],
        ]
      )
        if (!is_undef(k[1]) && !is_undef(_std))
          echo(str("impeller layout: ", k[0], " ", k[1], k[3], " departs from the standard's ", _std[k[2]], k[3]));
    }

    if (_swept != impeller_diameter)
      echo(str(
        "WARNING impeller: sweeps ", _swept, " mm but Po, D/T and the baffle clearance are computed on ",
        impeller_diameter, "; D/T is really ", stirred_tank_ratio(_swept, _vessel_bore), " and shaft power ",
        pow(_swept / impeller_diameter, 5), "x"
      ));

    echo(str(
      "impeller clearance: centreline ", _impeller_clearance, " mm off the floor = ",
      _clearance_ratio, " D",
      impeller_pumping(head_impeller_lower_type) == "axial" ? str(" (Oldshue allows ", _clearance_band[0], "-", _clearance_band[1], " for fluidfoils)") : "",
      ", C/T ",
      _impeller_clearance / _vessel_bore, "; ", _sparger_room, " mm under the lower impeller and ",
      _impeller_coverage, " mm (", _coverage_ratio, " D) of culture over the upper"
    ));

    if (_coverage_ratio < stirred_tank_coverage_minimum())
      echo(str(
        "WARNING impeller coverage: ", _coverage_ratio, " D of liquid over the upper impeller, under the ",
        stirred_tank_coverage_minimum(), " D floor (Oldshue: fluidfoils short-circuit to a low distance ",
        "above themselves); lower impeller_clearance_factor"
      ));

    echo(str(
      "impeller count: 2 on ", _liquid_height / impeller_diameter, " impeller diameters of liquid (H/T ",
      _liquid_to_bore, "), where the spacing band allows ", _count_bounds[0], " < n < ", _count_bounds[1],
      stirred_tank_impeller_count_fits(2, _liquid_height, impeller_diameter)
        ? ""
        : str(" - short for a pair, which costs the coverage above: ", _coverage_ratio, " D against the ",
          stirred_tank_coverage_minimum(), " D floor")
    ));

    // Oldshue's 1-2 d is a permissive allowance for fluidfoils; for a pitched blade the relevant
    // source is Fořt, who found hydraulic efficiency higher at C/D 1.0 than 0.5. Neither applies to
    // a radial impeller.
    if (impeller_pumping(head_impeller_lower_type) == "axial" && !stirred_tank_in_band(_clearance_ratio, _clearance_band))
      echo(str(
        "impeller clearance: ", _clearance_ratio, " D is below Oldshue's ", _clearance_band[0], "-",
        _clearance_band[1], " D for fluidfoils; the lower impeller is a ", impeller_name(head_impeller_lower_type),
        ", where Fořt found efficiency higher at C/D 1.0 than 0.5",
        ", and coverage over the upper impeller binds at ",
        (vessel_punt_height + _liquid_height - impeller_spacing - impeller_height_upper / 2
          - stirred_tank_coverage_minimum() * impeller_diameter) / impeller_diameter,
        " D (docs/agitation.md)"
      ));

    if (!stirred_tank_in_band(_impeller_ratio, _ratio_band))
      echo(str(
        "WARNING impeller: D/T of ", _impeller_ratio, " is outside the ", _ratio_band[0], "-", _ratio_band[1],
        " band; below it the impeller does not move enough fluid, above it an axial impeller loses its axial motion"
      ));

    if (!stirred_tank_in_band(head_impeller_spacing_factor(), _spacing_band))
      echo(str(
        "WARNING impeller: spacing of ", head_impeller_spacing_factor(), " D is outside the ", _spacing_band[0], "-",
        _spacing_band[1], " D band; too close costs up to 35% of the power imparted, too far mixes the zones poorly"
      ));

    // Pumping direction of each impeller, and so where the gas should go; the drawn parts do not
    // show it. An axial blade pumps according to its handedness and the shaft rotation, with the
    // upper mirrored against the lower. A radial one discharges toward the wall either way.
    _axial = [for (t = _impeller_types) impeller_pumping(t) == "axial"];
    _up = stirred_tank_lower_pumps_up(head_shaft_rotation);
    echo(str(
      "impeller pumping: shaft turns ", head_shaft_rotation > 0 ? "counter-clockwise" : "clockwise",
      " seen from above, so the lower impeller ", !_axial[0] ? "discharges radially" : _up ? "pumps up" : "pumps down",
      " and the upper ", !_axial[1] ? "discharges radially" : _up ? "pumps down" : "pumps up",
      ", with ", impeller_spacing - (impeller_height_lower + impeller_height_upper) / 2 - head_impeller_collar(head_impeller_lower_type, impeller_diameter),
      head_impeller_split(head_impeller_lower_type, impeller_diameter) ? " mm between the lower's blades" : " mm between the lower's collar",
      " and the upper's blades"
    ));

    if (_axial[0] && _axial[1] && !stirred_tank_pair_converges(head_shaft_rotation))
      echo(str(
        "WARNING impeller pumping: a diverging pair puts the discharges at opposite ends of the vessel, so no ",
        "single sparge ring sits in both (Birch & Ahmed); reverse head_shaft_rotation, see docs/agitation.md"
      ));

    // One line for the pair when both are fixed the same way, one per impeller when they are not.
    for (i = head_impeller_split(_impeller_types[0], impeller_diameter) == head_impeller_split(_impeller_types[1], impeller_diameter) ? [0] : [0, 1])
      let (
        _t = _impeller_types[i],
        _who = head_impeller_split(_impeller_types[0], impeller_diameter) == head_impeller_split(_impeller_types[1], impeller_diameter) ? "" : str(" (", ["lower", "upper"][i], ")"),
        _half_at = head_impeller_half_screw_at(_t),
        _half_z = head_impeller_half_screw_z(_impeller_spans[i])
      )
        echo(str(
          "impeller set screws", _who, ": ",
          head_impeller_split(_t, impeller_diameter) ? 2 * len(_half_at) : len(impeller_set_screw_at), " x ", set_screw_name(impeller_set_screw),
          " (", set_screw_part_number(impeller_set_screw), ") at ",
          head_impeller_split(_t, impeller_diameter) ? concat(_half_at, [for (a = _half_at) 360 - a]) : impeller_set_screw_at, " deg, ",
          _set_screw_engagement, " mm of thread in a ", _set_screw_hole, " mm tap hole, ",
          head_impeller_split(_t, impeller_diameter)
            ? str(
              "two through each half's hub between the blades, ", _half_z, " mm off the joint, leaving ",
              _half_z - _set_screw_hole / 2, " mm under the hole and ",
              _impeller_spans[i] / 2 - _half_z - _set_screw_hole / 2, " mm over it; the halves line up on ",
              impeller_pin_diameter, " mm filament pins at ", head_impeller_pin_at(), " deg"
            )
            : str("through a ", impeller_collar_height, " mm collar above the blades")
        ));

    for (i = [0, 1])
      if (head_impeller_split(_impeller_types[i], impeller_diameter)) {
        assert(
          impeller_shaft_draft == 0,
          "A split impeller's bore cannot taper: each half would narrow toward its own face. Set impeller_shaft_draft = 0."
        );
        assert(
          abs(head_impeller_pin_radius(impeller_shaft_hole_radius) - impeller_shaft_hole_radius) > impeller_pin_diameter / 2
          && abs(impeller_hub_radius - head_impeller_pin_radius(impeller_shaft_hole_radius)) > impeller_pin_diameter / 2,
          str("A ", impeller_pin_diameter, " mm pin hole does not fit in the hub's wall between the bore and its ", impeller_hub_radius, " mm radius.")
        );
      }

    for (i = [0, 1])
      if (impeller_split_disc && impeller_is_disc(_impeller_types[i]) && !head_impeller_split(_impeller_types[i], impeller_diameter))
        echo(str(
          "WARNING impeller print: the ", ["lower", "upper"][i], " impeller's ", _impeller_spans[i] / 2,
          " mm half cannot take a ", _set_screw_hole, " mm set-screw hole and a ", impeller_pin_depth,
          " mm pin, so it prints whole, standing on its blades with supports under the disc"
        ));

    // Two impellers are positioned along one shaft, so the bore is a slip fit and the screws hold.
    echo(str(
      "impeller bore: ", impeller_shaft_hole_radius * 2, " mm",
      impeller_shaft_draft == 0
        ? " straight"
        : str(" narrowing to ", impeller_shaft_hole_radius * 2 - impeller_shaft_draft, " at the bottom"),
      " over a ", shaft_diameter_min(_shaft), "-", shaft_diameter_max(_shaft), " mm shaft: ",
      _bore_tightest, " to ", _bore_loosest, " mm of slack, before print shrinkage"
    ));

    assert(
      _bore_tightest > 0,
      str(
        "The impeller bore closes on the shaft by ", -_bore_tightest,
        " mm, so it has to be driven on rather than slid; raise impeller_shaft_allow or lower impeller_shaft_draft."
      )
    );

    // The collar sits in the gap between the impellers.
    assert(
      head_impeller_collar(head_impeller_lower_type, impeller_diameter) < impeller_spacing - (impeller_height_lower + impeller_height_upper) / 2,
      str(
        "The lower impeller's ", head_impeller_collar(head_impeller_lower_type, impeller_diameter), " mm collar reaches into the ",
        impeller_spacing - (impeller_height_lower + impeller_height_upper) / 2, " mm gap above it."
      )
    );

    if (
      !(head_impeller_split(_impeller_types[0], impeller_diameter) && head_impeller_split(_impeller_types[1], impeller_diameter))
      && impeller_collar_height < _set_screw_hole + 2 * impeller_fin_width / 2
    )
      echo(str(
        "WARNING impeller set screws: a ", impeller_collar_height, " mm collar leaves ",
        (impeller_collar_height - _set_screw_hole) / 2, " mm of wall each side of a ", _set_screw_hole,
        " mm hole; raise impeller_collar_height"
      ));

    assert(
      _set_screw_reach <= 0,
      str(
        "A ", set_screw_length(impeller_set_screw), " mm set screw in a ", impeller_hub_radius,
        " mm hub stops ", _set_screw_reach, " mm short of the shaft and holds nothing."
      )
    );

    if (_set_screw_reach < -1)
      echo(str(
        "WARNING impeller set screws: the screw stands ", -_set_screw_reach, " mm proud of the hub; a shorter row or a hub of ",
        shaft_diameter(_shaft) / 2 + set_screw_length(impeller_set_screw), " mm sits flush"
      ));

    if (_set_screw_engagement < set_screw_diameter(impeller_set_screw))
      echo(str(
        "WARNING impeller set screws: ", _set_screw_engagement, " mm of thread is under one ",
        set_screw_diameter(impeller_set_screw), " mm diameter; in PETG the thread strips before the joint slips, grow impeller_hub_radius"
      ));
  }

  echo(str(
    "culture: ", _culture_volume, " L standing ", _liquid_height, " mm deep, ",
    _culture_volume / _vessel_capacity * 100, "% of the ", _vessel_capacity, " L capacity and ",
    _liquid_height / vessel_internal_height * 100, "% of the ", vessel_internal_height, " mm internal height"
  ));

  // 0.8 of capacity is the usual headspace allowance; it has no source, so it is a reference
  // value rather than a band
  echo(str(
    "culture headspace: ", _vessel_capacity - _culture_volume, " L of gas space at ",
    _build_fill_fraction * 100, "% of capacity",
    _build_fill_fraction > 0.8 ? str(", above the usual 0.8 by ", (_build_fill_fraction - 0.8) * 100, " points") : ""
  ));

  if (_shaft_drive) {
    for (i = [0, 1]) let (t = _impeller_types[i], _where = i == 0 ? "lower" : "upper")
      echo(str(
        "impeller, ", _where, ": ", impeller_name(t), " Po ", _impeller_po[i],
        _po_kind[i] == "measured"
          ? str(", measured", is_undef(impeller_power_number_tol(t)) ? " (no uncertainty given)" : str(" +/- ", impeller_power_number_tol(t)))
        : _po_kind[i] == "correlated"
          ? str(" and flow number ", _impeller_flow_number[i], " from Medek's correlation at ", impeller_blade_angle(t), " deg, ",
                len(_medek_departures[i]) == 0 ? "inside its validity envelope" : str("extrapolated on ", _medek_departures[i]))
        : str(", borrowed from ", impeller_name(head_impeller_po_fallback), " for want of a measurement or a blade angle; an over-estimate since twist lowers Po"),
        _po_kind[i] != "correlated" && !is_undef(_impeller_flow_number[i]) ? str("; flow number ", _impeller_flow_number[i], ", listed") : ""
      ));

    if (len(_drive_speeds) == 0)
      echo(str("drive: ", dc_motor_name(_motor), " registers no output speed, so no Re or dissipation follows"));

    // P is the larger impeller alone, a lower bound for the pair; the torque is the sum of both, an
    // upper bound. The peak is the larger of the two impeller peaks.
    for (s = _report_speeds)
      let (_rpm = s[1], _power = _pair_power_low(_rpm))
        echo(str(
          "drive ", s[0], " ", _rpm, " rpm: Re ", stirred_tank_reynolds(impeller_diameter, _rpm),
          ", tip ", stirred_tank_tip_speed(impeller_diameter, _rpm), " m/s, ", _power, " W into ",
          _culture_volume, " L = ", stirred_tank_mean_dissipation(_power, _culture_volume),
          " W/m3 mean, ",
          max([for (i = [0, 1]) stirred_tank_max_dissipation(impeller_diameter, _rpm, _impeller_po[i], _impeller_x[i])]),
          " W/kg peak",
          is_undef(_rated_torque) ? "" : str(
            ", pair under ", stirred_tank_torque(_pair_power_high(_rpm), _rpm), " Nm of ", _rated_torque, " Nm rated"
          )
        ));

    // The pair torque is an upper bound, so this flags a speed the drive may not reach.
    for (s = _report_speeds)
      if (!is_undef(_rated_torque) && stirred_tank_torque(_pair_power_high(s[1]), s[1]) > _rated_torque)
        echo(str(
          "WARNING drive: at ", s[0], " ", s[1], " rpm the pair may need up to ",
          stirred_tank_torque(_pair_power_high(s[1]), s[1]), " Nm, over the ", dc_motor_name(_motor),
          "'s ", _rated_torque, " Nm rating, so the shaft may settle below that speed"
        ));
  }

  if (len(_tc_port) > 0) {
    _tc_probe = head_port_probe(_tc_port[0]);
    _tc_iface = head_port_interface(_tc_port[0]);
    _tc_reach = head_thermocouple_depth(_tc_probe, _tc_iface);
    _tc_floor = head_floor_depth(lid_flange_height, vessel_internal_height, vessel_punt_height);
    _tc_surface = _tc_floor - vessel_punt_height - _liquid_height;
    // Engagement depends on the person fitting it, so both limits are checked.
    _tc_deepest = head_thermocouple_depth(_tc_probe, _tc_iface, 1);
    _tc_shallowest = head_thermocouple_depth(_tc_probe, _tc_iface, 0);

    echo(str(
      "thermocouple: ", thermocouple_probe_part_number(_tc_probe), " on ",
      npt_thread_name(thermocouple_probe_thread(_tc_probe)), ", tip ", _tc_reach, " mm below the lid at ",
      thermocouple_thread_engagement * 100, "% engagement, ", _tc_reach - _tc_surface, " mm under the surface with ",
      _tc_floor - _tc_reach, " mm to the floor; ", _tc_shallowest, " to ", _tc_deepest, " mm over the engagement range"
    ));

    assert(
      _tc_deepest < _tc_floor,
      str(
        "Thermocouple reaches ", _tc_deepest, " mm fully threaded but the floor is ", _tc_floor,
        " mm below the lid, so the tip would be ", _tc_deepest - _tc_floor, " mm through it."
      )
    );

    assert(
      _tc_shallowest > _tc_surface,
      str(
        "Thermocouple reaches ", _tc_shallowest, " mm not threaded in at all, and the culture starts ",
        _tc_surface, " mm below the lid, so the tip can sit in the headspace and read gas, not broth."
      )
    );
  }

  // The same two checks for the probes, whose depth is set by their collets.
  for (i = [for (j = [0:_n - 1]) if (head_port_type(_ports[j]) == "probe") j])
    let (
      _p = head_port_probe(_ports[i]),
      _tilt = head_probe_tilt(_ports[i], _do_tilt),
      _reach = head_probe_reach(_p, lid_flange_height, _tilt),
      _floor = head_floor_depth(lid_flange_height, vessel_internal_height, vessel_punt_height),
      _surface = _floor - vessel_punt_height - _liquid_height
    ) {
      echo(str(
        "probe: ", head_port_function(_ports[i]), " carries ", atlas_probe_name(_p), ", reaching ",
        _reach, " mm, tip ", _reach - _surface, " mm under the surface with ", _floor - _reach,
        " mm to the floor, leaning ", _tilt, " deg"
      ));

      assert(
        _reach < _floor,
        str(
          "The ", atlas_probe_name(_p), " probe on ", head_port_function(_ports[i]), " reaches ",
          _reach, " mm but the floor is ", _floor, " mm below the lid, so its tip would be ",
          _reach - _floor, " mm through it."
        )
      );

      assert(
        _reach > _surface,
        str(
          "The ", atlas_probe_name(_p), " probe on ", head_port_function(_ports[i]), " reaches ",
          _reach, " mm and the culture starts ", _surface,
          " mm below the lid, so its tip sits in the headspace and reads gas, not broth."
        )
      );
    }

  if (_shaft_drive) {
    // ----- transfer -----
    // Blend time and kLa, from the specific power above; see utils/stirred_tank.scad for the
    // reliability of each correlation.
    for (s = _report_speeds)
      let (
        _rpm = s[1],
        _power = _pair_power_low(_rpm),
        _pv = stirred_tank_mean_dissipation(_power, _culture_volume),
        _us = stirred_tank_superficial_gas_velocity(_sparge_flow, _vessel_bore)
      )
        echo(str(
          "transfer ", s[0], " ", _rpm, " rpm: blend to 95% in ",
          stirred_tank_blend_time(_vessel_bore, impeller_diameter, _pv), " s; kLa ",
          stirred_tank_kla_coalescing(_pv, _us), " 1/s coalescing, ",
          stirred_tank_kla_non_coalescing(_pv, _us), " 1/s not, at ", _us * 1000,
          " mm/s superficial gas"
        ));

    if (!is_undef(_pv_rated) && _pv_rated < _kla_band[0])
      echo(str(
        "transfer: kLa is van't Riet's air-water correlation, fitted over ", _kla_band[0], "-", _kla_band[1],
        " W/m3, and this vessel runs ", _pv_rated, "; an order of magnitude, not a number"
      ));

    if (_culture_volume / 1000 < _blend_band[0])
      echo(str(
        "transfer: blend time is Ruszkowski's, fitted on ", _blend_band[0], "-", _blend_band[1],
        " m3 fully baffled, and this is ", _culture_volume / 1000, " m3; it reproduces Hall's table at a tenth of that"
      ));

    if (is_undef(_encoder))
      echo(str("drive: ", dc_motor_name(_motor), " carries no encoder, so shaft speed is commanded, not measured"));
    else
      echo(str(
        "drive encoder: ", _encoder[0], " ppr x ", _encoder[1], " channels through ",
        gearbox_ratio(head_gearbox), ":1 = ", _encoder_counts, " counts per output turn, resolving ",
        60 / (_encoder_counts * encoder_speed_window), " rpm over ", encoder_speed_window * 1000, " ms"
      ));

    // ----- fit -----
    assert(
      impeller_spacing > (impeller_height_lower + impeller_height_upper) / 2,
      str("Impellers overlap: ", impeller_spacing, " mm apart but ", impeller_height_lower, " and ", impeller_height_upper, " mm tall.")
    );

    // Below this the lower impeller would extend past the end of the shaft.
    assert(
      _impeller_clearance - impeller_height_lower / 2 >= vessel_punt_height + shaft_jar_punt_clearance,
      str(
        "Lower impeller reaches ", _impeller_clearance - impeller_height_lower / 2,
        " mm off the floor but the shaft stops at ", vessel_punt_height + shaft_jar_punt_clearance,
        " mm; raise impeller_clearance_factor above ",
        (vessel_punt_height + shaft_jar_punt_clearance + impeller_height_lower / 2) / impeller_diameter, "."
      )
    );

    // An impeller in the headspace pumps air, so this checks submersion rather than fit.
    assert(
      _impeller_clearance + impeller_spacing + impeller_height_upper / 2 <= vessel_punt_height + _liquid_height,
      str(
        "Upper impeller reaches ", _impeller_clearance + impeller_spacing + impeller_height_upper / 2,
        " mm off the floor, past the ", vessel_punt_height + _liquid_height,
        " mm of culture there is to cover it."
      )
    );

    // Scaled from the bore, but it has to pass through the opening.
    assert(
      head_mouth_passes_impeller(vessel_opening_diameter, impeller_diameter),
      str(
        "Impeller sweeps ", 2 * head_impeller_swept_radius(impeller_diameter), " mm, past the ",
        vessel_opening_diameter, " mm opening it has to pass through."
      )
    );

    assert(
      shaft_jar_punt_clearance >= 0,
      str("Shaft is drawn ", -shaft_jar_punt_clearance, " mm into the jar's floor.")
    );

    // Shaft length above the lid for the coupling to grip.
    assert(
      shaft_protrusion >= head_shaft_min_protrusion(),
      str(
        "Shaft leaves ", shaft_protrusion, " mm above the lid's outer face and the ",
        sc_length(shaft_coupler), " mm coupling wants ", head_shaft_min_protrusion(),
        " to grip. No registered shaft is long enough for a ", vessel_internal_height,
        " mm vessel; the registry runs to ", max([for (t = shafts) shaft_length(t)]), " mm."
      )
    );

    echo(str(
      "shaft: ", shaft_name(_shaft), " (", shaft_part_number(_shaft), ") ",
      shaft_diameter_min(_shaft), "-", shaft_diameter_max(_shaft), " mm in a ",
      bb_bore(shaft_bearing), " mm bore: ", _fit_tightest, " to ", _fit_loosest, " mm"
    ));

    assert(
      sc_diameter1(shaft_coupler) == gearbox_output_shaft_dia(head_gearbox) &&
      sc_diameter2(shaft_coupler) == shaft_diameter(_shaft),
      str(
        "The ", shaft_coupling_name(shaft_coupler), " coupling bores ", sc_diameter1(shaft_coupler), " and ",
        sc_diameter2(shaft_coupler), " mm, for a ", gearbox_output_shaft_dia(head_gearbox),
        " mm gearbox shaft and a ", shaft_diameter(_shaft), " mm impeller shaft."
      )
    );

    // Where the two shafts actually end: the gearbox face sits on top of the mount and its shaft
    // extends down past the boss; the impeller shaft protrudes above the lid. They must not touch,
    // and the coupler, centred on the gap, has to grip each of them.
    _shaft_gap = motor_mount_height - head_gearbox_shaft_reach(head_gearbox) - shaft_protrusion;
    _shaft_grip = (sc_length(shaft_coupler) - _shaft_gap) / 2;
    assert(
      _shaft_gap > 0,
      str(
        "The gearbox's shaft ends ", -_shaft_gap, " mm into the impeller shaft; the mount has to stand ",
        "that much taller, and shaft_shaft_coupling_offset more, for a gap between them."
      )
    );
    // the set screws are near the coupler ends, so each shaft must reach a quarter of its length in
    assert(
      _shaft_grip >= sc_length(shaft_coupler) / 4,
      str(
        "A ", _shaft_gap, " mm gap leaves each shaft ", _shaft_grip, " mm in the ", sc_length(shaft_coupler),
        " mm coupler."
      )
    );
    echo(str(
      "shaft gap: ", _shaft_gap, " mm between the gearbox's shaft and the impeller shaft, centred in the ",
      sc_length(shaft_coupler), " mm coupler, so each shaft is in it by ", _shaft_grip, " mm"
    ));

    if (_mount_slenderness > 3)
      echo(str(
        "WARNING motor mount: ", _mount_slenderness, " diameters tall; ",
        is_undef(_build_shaft)
          ? str("the shaft is already the shortest row that reaches (", shaft_length(_shaft), " mm against ",
            head_shaft_length_needed(lid_flange_height, vessel_internal_height), " needed) and the registry steps by 200")
          : str("head_shaft pins ", shaft_name(_shaft), " where undef would pick ",
            shaft_name(head_shaft_for(lid_flange_height, vessel_internal_height)))
      ));

    if (_mount_slenderness > 5)
      echo(str(
        "WARNING motor mount: ", motor_mount_height, " mm on a ", _mount_body_d, " mm body is ", _mount_slenderness,
        " diameters; a printed telescoping tube that slender will not hold a rigid coupling in alignment"
      ));

    echo(str("motor mount height: ", motor_mount_height / 10, " cm"));

    echo(str(
      "motor mount: 4 x ", heat_set_insert_name(motor_mount_base_insert), " inserts on a ", head_motor_mount_screw_radius(_mount_body_d) * 2,
      " mm circle, ", screw_length(motor_mount_base_screw, _joint_grip, 0, insert=motor_mount_base_insert),
      " mm M", insert_screw_diameter(motor_mount_base_insert), " screws, ", _insert_floor, " mm of lid left under them, ",
      _insert_to_bearing, " mm to the bearing pocket"
    ));
  }

  // --- the pocket and the inserts, which a bearing lid has with either drive ---
  if (_seated) {
    assert(
      screw_radius(motor_mount_base_screw) * 2 == insert_screw_diameter(motor_mount_base_insert),
      str(
        "The motor mount takes an M", screw_radius(motor_mount_base_screw) * 2, " screw into an insert sized for M",
        insert_screw_diameter(motor_mount_base_insert), "."
      )
    );

    assert(
      _insert_floor >= lid_blind_pocket_floor_min,
      str(
        "A ", heat_set_insert_name(motor_mount_base_insert), " insert leaves ", _insert_floor, " mm of lid before the culture; ",
        lid_blind_pocket_floor_min, " mm is the least this lid keeps."
      )
    );

    assert(
      _bearing_floor >= lid_blind_pocket_floor_min,
      str(
        "A ", bb_name(shaft_bearing), " bearing leaves ", _bearing_floor, " mm of lid before the culture; ",
        lid_blind_pocket_floor_min, " mm is the least this lid keeps."
      )
    );

    assert(
      bearing_hole_allowance >= 0,
      str("Bearing hole allowance of ", bearing_hole_allowance, " mm is negative, so the pocket is cut under the bearing.")
    );

    assert(
      _bearing_seal_stretch >= 0,
      str(
        "The ", oring_name(bearing_oring), " bearing seal has an ID of ",
        oring_inner_diameter(bearing_oring), " mm on a ", bb_diameter(shaft_bearing),
        " mm bearing, so it would have to be compressed onto it rather than seated."
      )
    );

    // The groove has to fit inside the pocket with wall on each side.
    assert(
      head_bearing_gland_z() - head_bearing_gland_length() / 2 > 0
        && head_bearing_gland_z() + head_bearing_gland_length() / 2 < bb_width(shaft_bearing),
      str(
        "A ", head_bearing_gland_length(), " mm seal groove centred at ", head_bearing_gland_z(),
        " does not fit inside a ", bb_width(shaft_bearing), " mm pocket."
      )
    );

    assert(
      _insert_to_bearing > 0,
      str(
        "Motor mount inserts on a ", head_motor_mount_screw_radius(_mount_body_d) * 2, " mm circle overlap the bearing seal groove by ",
        -_insert_to_bearing, " mm."
      )
    );

    echo(str(
      "bearing seal: ", oring_name(bearing_oring), " on the ", bb_name(shaft_bearing), "'s ",
      bb_diameter(shaft_bearing), " mm rim at ", _bearing_seal_stretch * 100, "% stretch, in a groove to ",
      head_bearing_gland_diameter(), " mm, ",
      oring_rod_gland_squeeze(bb_diameter(shaft_bearing), head_bearing_gland_diameter(),
                    oring_cross_section(bearing_oring)) * 100,
      "% radial squeeze, ", _insert_to_bearing, " mm from the nearest mount insert"
    ));

    if (_blank)
      echo(str(
        "bearing blank: a ", bb_diameter(shaft_bearing), " mm boss ", bb_width(shaft_bearing) - bearing_blank_seat,
        " mm into the ", bb_diameter(shaft_bearing) + bearing_hole_allowance, " mm pocket, sealed by the same ring; a ",
        shaft_diameter(_shaft), " mm pin fills the ", shaft_diameter(_shaft) + bearing_hole_allowance,
        " mm bore to the lid's underside; held by the mount's four ",
        screw_length(motor_mount_base_screw, _joint_grip, 0, insert=motor_mount_base_insert), " mm M",
        insert_screw_diameter(motor_mount_base_insert), " screws"
      ));
  }

  assert(
    !_has_baffles || _baffle_width > 0,
    str(
      "A ", impeller_diameter, " mm impeller leaves no room for a baffle on a ",
      head_port_circle_radius(vessel_opening_diameter) * 2, " mm port circle at ",
      baffle_impeller_clearance, " mm running clearance, after ", _baffle_lean_at_lower, " mm of lean."
    )
  );

  echo(
    _wall
      ? str(
        "baffles: ", len(wall_baffle_at), " on the wall cage at ", wall_baffle_at, " deg, ", _cage_width, " x ",
        _cage_wetted, " mm wetted, ", _cage_bore - _cage_out, " mm (T/72) off the glass; ", _cage_area_ratio,
        " of Oldshue's four-at-T/12 reference area"
      )
    : !_has_baffles
      ? "baffles: none on this lid, so the vessel is unbaffled and will swirl rather than mix"
      : str(
        "baffles: ", len(_baffle_at), " x ", _baffle_width, " x ", _baffle_length, " mm (",
        baffle_max_length, " mm clears the floor), ", _baffle_wetted, " mm submerged; ",
        _baffle_area_ratio, " of Oldshue's four-at-T/12 reference area"
      )
  );

  if (_has_baffles && _baffle_area_ratio < 0.9)
    echo(str(
      "WARNING baffles: ", _baffle_area_ratio, " of the reference projected area; ",
      _baffle_length < baffle_max_length
        ? str("hanging these ", len(_baffle_at), " to the full ", baffle_max_length, " mm would give ", _baffle_ratio_at_depth, ", ")
        : "depth is spent, ",
      len(_next_baffle_count) > 0
        ? str(_next_baffle_count[0], " plates (the next count that spaces equally on ", _n, " ports) would give ",
          stirred_tank_baffle_area_ratio(_vessel_bore, _liquid_height, _next_baffle_count[0], _baffle_width, _baffle_wetted))
        : str(len(_baffle_at), " is the most this port circle spaces equally"),
      "; see docs/agitation.md"
    ));

  if (_wall) {
    assert(
      (_shaft_drive || _magnetic) && !_ring,
      str("The wall cage is checked against the shaft and magnetic drives with the arm or the loop; this build is a ", _drive, " drive with the ", _sparger, ".")
    );
    assert(
      _cage_travel >= baffle_cage_travel_min(),
      str("The wall cage's blades slide ", _cage_travel, " mm on this jar, and run free between their detents only past ",
        baffle_cage_travel_min(), " mm: the hoop's width, a detent and its play at each end.")
    );
    // The arm runs inward from its riser, which the hardware check covers. The loop C and hook also
    // stay inside the riser, so this holds by construction; the assert reports it if that changes.
    assert(
      !_loop || _sparge_loop_radius + sparge_tube_extent() / 2 + wall_baffle_hardware_clearance <= baffle_cage_bar_tip(_cage_mouth),
      str("The sparge loop reaches r ", _sparge_loop_radius + sparge_tube_extent() / 2, " and the cage's bars' tips stand at r ",
        baffle_cage_bar_tip(_cage_mouth), ", inside ", wall_baffle_hardware_clearance, " mm of it.")
    );
    assert(_cage_travel > 0 && _cage_ro < _cage_mouth, "The wall cage's blades already pass the mouth; it needs no hoops.");
    assert(!is_undef(_cage_key), "The wall cage's arm catches the air inlet's riser, and this lid has no air_in port.");
    assert(
      !head_wall_angle_in(_cage_key[0], _cage_gap[0], _cage_gap[1]),
      str("The air inlet's riser at ", _cage_key[0], " deg hangs in the hoops' gap, ", _cage_gap, " deg, where there is no hoop for the arm.")
    );
    assert(
      len([for (a = _cage_probe_at) if (!head_wall_angle_in(a, _cage_gap[0], _cage_gap[1])) a]) == 0,
      str("A probe hangs at ", _cage_probe_at, " deg and the hoops' gap is ", _cage_gap, " deg; the hoops would cut through it.")
    );
    assert(
      _cage_ri - _cage_hardware >= wall_baffle_hardware_clearance
      && baffle_cage_bar_tip(_cage_mouth) - _cage_hardware >= wall_baffle_hardware_clearance,
      str("The tubes and thermocouple reach r ", _cage_hardware, "; the hoops start at r ", _cage_ri, " and the bars' tips at r ",
        baffle_cage_bar_tip(_cage_mouth), ", inside ", wall_baffle_hardware_clearance, " mm of them.")
    );
    assert(
      head_glass_radius_min(vessel, _cage_top, _cage_top + baffle_cage_hoop_height()) - _cage_ro >= wall_baffle_glass_clearance,
      str("The top hoop, at ", _cage_top, " mm over the floor, meets the shoulder: the glass closes to r ",
        head_glass_radius_min(vessel, _cage_top, _cage_top + baffle_cage_hoop_height()), " against its r ", _cage_ro, ".")
    );
    assert(
      head_glass_radius_min(vessel, _cage_surface, _cage_blade_top) - _cage_out >= wall_baffle_glass_clearance,
      str("The blades' tops, over the culture to ", _cage_blade_top, " mm, meet the shoulder: the glass closes to r ",
        head_glass_radius_min(vessel, _cage_surface, _cage_blade_top), " against their outer edge at r ", _cage_out, ".")
    );
    assert(
      min([for (z = _cage_pad_zones) head_glass_radius_min(vessel, z[0], z[1])]) >= _cage_bore - 0.01,
      "A wall cage pad sits where the glass curves, off the straight bore it is sized to."
    );
    assert(
      head_glass_radius_min(vessel, _cage_blade_bottom, _cage_blade_bottom + baffle_cage_pad_from_bottom()) - _cage_out >= wall_baffle_glass_clearance
      && _cage_blade_bottom - head_floor_rise(vessel, _cage_in, _cage_out) >= wall_baffle_glass_clearance,
      str("The blades' feet, at ", _cage_blade_bottom, " mm, meet the glass at the base's corner.")
    );
    echo(str(
      "baffle cage: hoops of r ", _cage_ri, "-", _cage_ro, " pass the ", vessel_opening_diameter, " mm mouth flat, ",
      _cage_mouth - _cage_ro, " mm a side; each blade slides in ", _cage_travel, " mm to its stop, its pads then at r ",
      baffle_cage_slid_pad(_cage_bore, _cage_mouth), ", and out to ",
      _cage_bore - _cage_out - _cage_pad, " mm off the glass at its pads; the top hoop stands ",
      wall_baffle_surface_clearance, " mm over the culture, the bottom on a ", _cage_foot, " mm footing; the gap at ",
      _cage_gap, " deg holds the probes at ", _cage_probe_at, " deg; the arm catches air_in's riser at ", _cage_key[0], " deg"
    ));
    echo(str(
      "baffle cage ports: ", len(_cage_moved) == 0 ? "no probe moves" : str("moved ", _cage_moved, " deg"),
      "; blanks at ", _cage_blanks, " deg, where the lid's plates hung"
    ));
    echo(str(
      "baffle cage print: hoop_top, hoop_bottom (its mirror image) and ", len(wall_baffle_at), " blades of ",
      _cage_blade_top - baffle_cage_bar_low(_cage_bottom, _cage_foot), " mm, flat"
    ));
    echo(str(
      "baffle cage clearance: the blades' inner edge at r ", _cage_in, ", ",
      _shaft_drive
        ? str(_cage_in - head_impeller_swept_radius(impeller_diameter), " mm outside the impellers")
        : str(_cage_in - stir_bar_length(_stir_bar) / 2, " mm outside the stir bar's sweep"),
      "; the hoops ",
      _cage_ri - _cage_hardware, " mm and the bars' tips ", baffle_cage_bar_tip(_cage_mouth) - _cage_hardware,
      " mm off the tubes and thermocouple"
    ));
    // impeller torque, so shaft drive only; no measurement exists for a stir bar
    if (_shaft_drive)
    echo(str(
      "baffle cage load: ", _cage_load, " N each at ", _baffle_rpm, " rpm, and the air inlet's riser stops the cage turning with ",
      _cage_key_load, " N at r ", port_circle_radius, "; reasoned, not cited"
    ));
  }

  // Loaded by impeller torque and excited at shaft speeds, so shaft drive only.
  if (_has_baffles && _shaft_drive)
    echo(str(
      "baffle plate: ", _baffle_load, " N each, deflecting ", _baffle_deflection, " mm at the tip",
      _baffle_segments < 2 ? "" : str(" (", _baffle_joint_deflection, " mm of it the joints)"),
      "; first mode ", _baffle_frequency, " Hz against ", stirred_tank_shaft_frequency(_baffle_rpm),
      " Hz shaft and ", [for (t = _impeller_types) stirred_tank_blade_frequency(_baffle_rpm, impeller_blades(t))],
      " Hz blade passing, lower and upper, at ", _baffle_rpm, " rpm (the mode is the solid plate's; the joints soften it)"
    ));

  if (_has_baffles)
    echo(str(
      "baffle print: ", _baffle_segments, " piece", _baffle_segments == 1 ? "" : "s",
      " of ", _baffle_length / _baffle_segments, " mm, tallest standing ", _baffle_piece_height,
      " mm against a ", baffle_segment_height_max, " mm slenderness cap",
      _baffle_piece_height > baffle_segment_height_max ? str(" (pinned at ", _baffle_segments, ", over the cap)") : "",
      _baffle_segments < 2
        ? ""
        : str("; the dovetail leaves ", baffle_joint_neck, " mm of ", baffle_thickness,
              " crossing each joint, ", head_baffle_joint_stiffness_ratio(), " of the plate's second moment")
    ));

  if (_has_baffles && _shaft_drive)
    echo(str(
      "baffle clearance: ", _baffle_gap, " mm nominal to the impeller, less ", _baffle_lean_at_lower,
      " mm the coupling's ", bayonet_allowance(head_interface_for("baffle", 0)),
      " mm of play allows at the lower impeller = ", _baffle_gap - _baffle_lean_at_lower, " mm running",
      _baffle_gap - _baffle_lean_at_lower < 0 ? " - the plate can reach the blades" : ""
    ));

  if (_has_baffles && _shaft_drive && _baffle_deflection > _baffle_width / 10)
    echo(str(
      "WARNING baffle plate: ", _baffle_deflection, " mm of tip deflection is over a tenth of the ",
      _baffle_width, " mm plate, so it bends away from the swirl rather than blocking it; thicken it (the lock bore allows ",
      bayonet_baffle_width(head_interface_for("baffle", 0), baffle_thickness, baffle_bore_clearance) > _baffle_width
        ? "more" : "no more", ")"
    ));

  if (_has_baffles && _shaft_drive)
    echo(str(
      "baffle resonance: the ", _baffle_frequency, " Hz mode is crossed by ",
      _baffle_crossings[0][0], " at ", _baffle_crossings[0][1], " rpm and by ",
      _baffle_crossings[1][0], " at ", _baffle_crossings[1][1], " rpm, against a ",
      _drive_rpm_lo, "-", _baffle_rpm, " rpm band; ",
      len(_baffle_crossings_in_band) == 0
        ? str("neither is a speed this drive is asked to hold, the nearest clears the band by ",
          _baffle_crossing_clearance * 100, "%")
        : "that is a speed it is asked to hold"
    ));

  if (_has_baffles && _shaft_drive && len(_baffle_crossings_in_band) > 0)
    echo(str(
      "WARNING baffle plate: ", _baffle_crossings_in_band[0][0], " crosses its ", _baffle_frequency,
      " Hz mode at ", _baffle_crossings_in_band[0][1], " rpm, inside the ", _drive_rpm_lo, "-", _baffle_rpm,
      " rpm the drive runs; thickness raises the crossing as t^1.5 and length lowers it as 1/L^2"
    ));

  // ----- sparge ring -----
  //
  // The feed comes down through the air inlet, which must not have a baffle in its sector.
  assert(
    head_port_type(head_ports_for(vessel_opening_diameter)[head_sparge_feed_port(vessel_opening_diameter)]) == "tube",
    str("the air_in port, ", head_sparge_feed_port(vessel_opening_diameter), ", is a \"", head_port_type(head_ports_for(vessel_opening_diameter)[head_sparge_feed_port(vessel_opening_diameter)]),
        "\", not a tube.")
  );

  assert(
    len(_support_bores) == 0 || min(_support_bores) * 2 >= steel_tube_od(sparge_riser_tube),
    str(
      "sparge support: ", [for (i = _sparge_support_ports) head_port_function(_ports[i])],
      " - the narrowest of those ports bores ",
      min(_support_bores) * 2, " mm and the support tube is ", steel_tube_od(sparge_riser_tube),
      " mm across, so it will not go through"
    )
  );

  assert(
    _baffles == "lid" || _baffles == "wall",
    str("head: no baffles named \"", _baffles, "\"; the lid's plates are \"lid\" and the cage is \"wall\".")
  );
  assert(
    _condenser == "none" || _condenser == "coil",
    str("The condenser is \"", _condenser, "\"; it is none or coil.")
  );
  assert(
    _sparger == "ring" || _sparger == "arm" || _sparger == "loop",
    str("The sparger is \"", _sparger, "\"; it is ring, arm or loop.")
  );
  // The ring centres the draft tube; the arm and loop sit under an impeller, which an airlift lacks.
  assert(
    !_airlift || _ring,
    str("The airlift's draft tube is centred by the ring, and this build fits the ", _sparger_noun, "; an airlift takes the ring.")
  );

  if (_ring) {
    echo(str(
      "sparge ring: ", _sparge_ring_diameter, " mm",
      !_shaft_drive ? "" : str(
        " = ", _sparge_ring_ratio, " D (band ",
        stirred_tank_sparge_ring_band()[0], "-", stirred_tank_sparge_ring_band()[1],
        ", equal-swept-volume ", stirred_tank_sparge_ring_equal_volume_ratio(), ")"
      ),
      ", ", _sparge_ring_height, " mm off the floor",
      head_gas_driven(_drive)
        ? str(", its underside ", sparge_ring_floor_gap, " mm over the highest glass under it, which stands ",
              head_ring_floor_rise(vessel, _ring_cap), " mm off the floor")
      : !_shaft_drive ? ", where the shaft drive's impellers would put it" : str(
        " - ", _sparge_ring_height - _impeller_clearance, " above the lower impeller and ",
        _impeller_clearance + impeller_spacing - _sparge_ring_height, " below the upper"
      )
    ));

    echo(str(
      "sparge ring fits: ",
      _airlift ? str(sparge_ring_clearance, " mm to the draft tube, ") : str(_sparge_baffle_gap, " mm to the baffles, "),
      _sparge_mouth_gap,
      " mm to the jar's mouth on the way in; a ", sparge_tube(), " mm tube reaching ",
      sparge_tube_extent(), " across its corners, on a ", sparge_bore(), " mm bore of ",
      PI / 4 * pow(sparge_bore(), 2), " mm2"
    ));

    sparger_report(
      radii=_sparge_radii, holes=_sparge_holes, hole_diameter=sparge_hole_diameter,
      tube=sparge_tube(), bore=sparge_bore(), gas_flow=_sparge_flow, paths=2
    );

    // `just check-holes` renders with -D sparge_hole_probes=true and tests each point against the
    // mesh, so the probes are echoed where the part is drawn
    if (sparge_hole_probes)
      sparger_hole_probes(
        radii=_sparge_radii, holes=_sparge_holes, tube=sparge_tube(),
        section_facets=sparge_tube_facets, feed_angle=_sparge_feed_angle,
        origin=[0, 0, _sparge_ring_top_z]
      );

    echo(str(
      "sparge holes: ", sparge_hole_count, " x ", sparge_hole_diameter, " mm at ",
      PI * _sparge_ring_diameter / sparge_hole_count, " mm spacing; at ", _design_vvm,
      " vvm that is ", _sparge_flow * 60000, " L/min through them at ", _sparge_velocity, " m/s"
    ));

    if (!stirred_tank_in_band(_sparge_ring_ratio, stirred_tank_sparge_ring_band()))
      echo(str(
        "WARNING sparge ring: ", _sparge_ring_ratio, " D is outside the ",
        stirred_tank_sparge_ring_band()[0], "-", stirred_tank_sparge_ring_band()[1],
        " D band; the mouth places it, so this jar's mouth and bore are too far apart for a ring that suits both"
      ));
  } else if (_loop) {
    // The C of the loop is in the axisymmetric obstacle list as a whole ring, so the probes are
    // checked against it there. The remaining checks are the floor below it, the impeller above it
    // and the shaft inside it. The baffles outside it set its radius, so their gap is reported
    // rather than asserted. The hook is not around the axis: it extends from the riser bearing
    // outside the curl, toward the next plate, so its gap to each plate is measured in plan with
    // both at full lean.
    _loop_inner = _sparge_loop_radius - sparge_tube_extent() / 2;
    // Remaining gap between the loop and a plate once both have leaned toward each other.
    _loop_baffle_gap = port_circle_radius - _baffle_width / 2 - _sparge_loop_lean - _sparge_loop_riser_lean
      - (_sparge_loop_radius + sparge_tube_extent() / 2);
    _loop_set_by = [for (b = _sparge_loop_bounds) if (b[1] == _sparge_loop_radius) b[0]][0];
    _loop_hook_gap = !_has_baffles ? undef
      : min([
        for (i = _baffle_at)
          let (_u = [cos(i * 360 / _n - _sparge_feed_angle), sin(i * 360 / _n - _sparge_feed_angle)])
            for (p = sparge_loop_hook_points(_sparge_loop_radius, port_circle_radius, sparger_bend(sparge_tube())))
              head_point_segment_distance(p, (port_circle_radius - _baffle_width / 2) * _u, (port_circle_radius + _baffle_width / 2) * _u)
      ]) - baffle_thickness / 2 - sparge_tube_extent() / 2 - _sparge_loop_lean - _sparge_loop_riser_lean;

    assert(
      _cap_z - sparge_tube_extent() / 2 > vessel_punt_height,
      str("The sparge loop's underside is ", _cap_z - sparge_tube_extent() / 2, " mm off the floor, under the ", vessel_punt_height, " mm punt.")
    );
    assert(
      _cap_z + sparge_tube_extent() / 2 < _impeller_clearance - impeller_height_lower / 2,
      str(
        "The sparge loop's top is ", _cap_z + sparge_tube_extent() / 2, " mm off the floor and the lower impeller's blades start at ",
        _impeller_clearance - impeller_height_lower / 2, "; lower it with sparge_cap_drop."
      )
    );
    assert(
      !_shaft_drive || _loop_inner > shaft_diameter(_shaft) / 2,
      str("The sparge loop's inside is at r ", _loop_inner, " and the ", shaft_diameter(_shaft), " mm shaft's surface at r ", shaft_diameter(_shaft) / 2, ".")
    );
    assert(
      !_has_baffles || _loop_hook_gap > 0,
      str("The sparge loop's hook runs ", _has_baffles ? -_loop_hook_gap : 0, " mm into a baffle once both have leaned.")
    );

    echo(str(
      "sparge loop: ", 2 * _sparge_loop_radius, " mm = ", _sparge_loop_ratio, " D (band ",
      stirred_tank_sparge_ring_band()[0], "-", stirred_tank_sparge_ring_band()[1], ", equal-swept-volume ",
      stirred_tank_sparge_ring_equal_volume_ratio(), "), set by ", _loop_set_by, "; ", _cap_z, " mm off the floor, ",
      sparge_cap_drop, " mm under the lower impeller's blades, hung from the air inlet's riser at r ", port_circle_radius
    ));
    echo(str(
      "sparge loop fits: ",
      _has_baffles
        ? str(
          _loop_baffle_gap, " mm to the baffles after ", _sparge_loop_lean, " mm of their lean at its height and ",
          _sparge_loop_riser_lean, " of its riser's, ", _loop_hook_gap, " mm from its hook to the nearest, "
        )
        : "",
      head_ring_mouth_gap(vessel_opening_diameter, impeller_diameter, _sparge_loop_radius), " mm to the jar's mouth, ",
      _loop_inner - shaft_diameter(_shaft) / 2, " mm inside it to the shaft"
    ));
    if (!stirred_tank_in_band(_sparge_loop_ratio, stirred_tank_sparge_ring_band()))
      echo(str(
        "WARNING sparge loop: ", _sparge_loop_ratio, " D is outside the ", stirred_tank_sparge_ring_band()[0], "-",
        stirred_tank_sparge_ring_band()[1], " D band; ", _loop_set_by, " placed it"
      ));

    sparge_loop_report(
      radius=_sparge_loop_radius, sweep=sparge_loop_sweep, holes=sparge_loop_hole_count,
      hole_diameter=sparge_hole_diameter, bore=sparge_bore(), gas_flow=_sparge_flow
    );

    // It hangs from one riser, like the arm, so its socket has the same boss and screw as the arm.
    echo(str(
      "sparge loop socket: the arm's, ", _sparge_feed_depth, " mm deep, its bore ", sparge_feed_bore, " mm at the mouth to ",
      _sparge_feed_bottom, " at the bottom, a press fit over the lower ",
      _sparge_feed_depth * sparge_socket_press / (sparge_socket_allow + sparge_socket_press), " mm, in a ", _sparge_cap_boss,
      " mm boss filled down to the loop's underside, one ", set_screw_name(sparge_plug_screw), " biting the riser by ", _cap_bite,
      " mm; it hangs on that riser alone, ", _hung_k, " N/mm at the loop, ", _hung_lever, " mm under the riser's end"
    ));
    // Same as the ring warning when it has no supports: the force from the flow is not known.
    // Neither is the torque: the swirl acting on a C around the shaft turns it about the riser,
    // resisted only by the port seal, which is not calculated here.
    if (_has_baffles)
      echo(str(
        "WARNING sparge loop: it hangs on the feed riser alone; ", _loop_baffle_gap * _hung_k,
        " N sideways closes its gap to the baffles, and turning it on its riser is not priced"
      ));

    if (sparge_hole_probes)
      sparge_loop_hole_probes(
        radius=_sparge_loop_radius, sweep=sparge_loop_sweep, holes=sparge_loop_hole_count, tube=sparge_tube(),
        bore=sparge_bore(), section_facets=sparge_tube_facets, origin=[0, 0, _floor_z + _cap_z],
        bearing=_sparge_feed_angle
      );
  } else {
    // The arm exists only at the air inlet bearing, so its clearances are checked here rather than
    // in the axisymmetric obstacle list: the floor below it, the shaft it extends toward, and the
    // lower impeller above it.
    assert(
      _cap_z - sparge_tube_extent() / 2 > vessel_punt_height,
      str("The sparge arm's underside is ", _cap_z - sparge_tube_extent() / 2, " mm off the floor, under the ", vessel_punt_height, " mm punt.")
    );

    assert(
      !_shaft_drive || port_circle_radius - _cap_reach - sparge_tube_extent() / 2 > shaft_diameter(_shaft) / 2,
      str(
        "The sparge arm reaches r ", port_circle_radius - _cap_reach - sparge_tube_extent() / 2,
        " and the ", shaft_diameter(_shaft), " mm shaft's surface is at r ", shaft_diameter(_shaft) / 2, "."
      )
    );

    assert(
      _cap_z + sparge_tube_extent() / 2 < _impeller_clearance - impeller_height_lower / 2,
      str(
        "The sparge arm's top is ", _cap_z + sparge_tube_extent() / 2, " mm off the floor and the lower impeller's blades start at ",
        _impeller_clearance - impeller_height_lower / 2, "; lower it with sparge_cap_drop."
      )
    );

    assert(
      sparge_arm_bored(_cap_reach, sparger_bend(sparge_tube()), sparger_plug_depth()) > sparge_hole_diameter,
      str("A ", _cap_reach, " mm arm has no room for a hole past its elbow and its ", sparger_plug_depth(), " mm end.")
    );

    echo(str(
      "sparge arm: from the air inlet's riser at r ", port_circle_radius, " in to r ", port_circle_radius - _cap_reach,
      ", ", _cap_z, " mm off the floor, ", sparge_cap_drop, " mm under the lower impeller's blades",
      _shaft_drive ? str(", ", sparge_cap_shaft_clearance, " mm short of the shaft") : "",
      "; at ", _design_vvm, " vvm that is ", _sparge_flow * 60000, " L/min"
    ));

    sparge_arm_report(
      reach=_cap_reach, holes=_cap_holes, hole_diameter=sparge_hole_diameter, tube=sparge_tube(),
      bore=sparge_bore(), gas_flow=_sparge_flow
    );

    echo(str(
      "sparge arm socket: ", _sparge_feed_depth, " mm deep, its bore ", sparge_feed_bore, " mm at the mouth to ",
      _sparge_feed_bottom, " at the bottom, a press fit over the lower ",
      _sparge_feed_depth * sparge_socket_press / (sparge_socket_allow + sparge_socket_press), " mm, in a ", _sparge_cap_boss,
      " mm boss of the tube's own section filled down to the arm's underside; one ",
      set_screw_name(sparge_plug_screw), " (", set_screw_part_number(sparge_plug_screw),
      ") through its ", sparge_cap_boss_wall, " mm wall bites the riser by ", _cap_bite, " mm; the end is open through a ",
      2 * set_screw_tap_radius(sparge_plug_screw), " mm pilot in ", sparger_plug_depth(), " mm of stock and plugged by another"
    ));

    if (sparge_hole_probes)
      sparge_arm_hole_probes(
        reach=_cap_reach, holes=_cap_holes, tube=sparge_tube(), bore=sparge_bore(), section_facets=sparge_tube_facets,
        origin=[port_circle_radius * cos(_sparge_feed_angle), port_circle_radius * sin(_sparge_feed_angle), _floor_z + _cap_z],
        bearing=_sparge_feed_angle + 180
      );
  }

  // The ring is placed to satisfy both gaps, so an assert on either would never fire. What is
  // worth reporting is the cost of that placement, which applies only to a ring build; the arm does
  // not affect the plates.
  _baffle_width_unringed = head_baffle_width(vessel_opening_diameter, impeller_diameter, _baffle_lean_at_lower, false);
  if (_has_baffles && _ring && _baffle_width < _baffle_width_unringed)
    echo(str(
      "sparge ring: the ring is what caps the baffles here, at ", _baffle_width,
      " mm, where they would otherwise be ", _baffle_width_unringed,
      " mm; room outside a baffle does not grow with the mouth"
    ));

  // This ratio is why even flow is not a design target here.
  echo(str(
    "sparge holes: capillary ", stirred_tank_capillary_pressure(sparge_hole_diameter),
    " Pa to launch a bubble against ", stirred_tank_orifice_pressure(_sparge_hole_velocity),
    " Pa to push gas through, so the holes will not all flow evenly, which Rewatkar & Joshi find does not matter near the impeller"
  ));

  // Only pairs that share a height are reported.
  for (h = _hanging)
    for (o = _obstacles)
      let (_gap = meridian_clearance(h[1], o[1]))
        if (!is_undef(_gap)) {
          echo(str(
            "reach clearance: ", h[0], " passes the ", o[0], " with ", _gap,
            " mm of radial room, over the ", o[1][2], " to ", o[1][3], " mm the two share"
          ));

          assert(
            _gap > 0,
            str(h[0], " runs through the ", o[0], " by ", -_gap, " mm radially, over the heights they share.")
          );
        }

  if (_shaft_drive && len(_do_probe) > 0)
    let (
      _do = head_port_probe(_do_probe[0]),
      _face = PI / 4 * pow(atlas_probe_tip_dia(_do), 2),
      _needed = do_probe_flow_requirement * 1000 / 60 / _face
    ) {
      // the flow past the face needs the upper impeller flow number; the plume check below does not
      if (!is_undef(_impeller_flow_number[1]))
      for (sp = _drive_speeds)
        let (
          _v = stirred_tank_circulation_velocity(
            _impeller_flow_number[1], sp[1], impeller_diameter, _vessel_bore
          ) * 1000
        )
          echo(str(
            "DO probe feed ", sp[0], " ", sp[1], " rpm: the upper impeller turns the vessel over at ", _v,
            " mm/s mean and the probe needs ", _needed, " mm/s past its face, ", _v / _needed,
            "x; mean, not local"
          ));

      // Position of the sensing face relative to the ring of bubbles; the gas path is not modelled
      if (_ring || _loop)
      let (
        _tip = head_probe_axis_at(
          vessel_opening_diameter, lid_flange_height,
          bayonet_probe_port_collet_drop(_do, probe_port_transition_length)
          + atlas_probe_body_height(_do) + atlas_probe_tip_height(_do),
          head_probe_tilt(_do_probe[0], _do_tilt)
        ),
        _bubble_r = _ring ? _sparge_ring_radius : _sparge_loop_radius,
        _over = _tip[1] - (_floor_z + (_ring ? _sparge_ring_height : _cap_z))
      )
      {
        echo(str(
          "DO probe in the gas: its face sits ", abs(_over), _over >= 0 ? " mm above" : " mm below",
          " the sparge ", _sparger_noun, "'s centreline and ", abs(_tip[0] - _bubble_r),
          " mm off its radius; where the bubbles go is a bench question"
        ));

        // the gas rises, so a face below the ring is clear of it at any radius
        if (_over > 0 && abs(_tip[0] - _bubble_r)
          < sparge_tube_extent() / 2 + atlas_probe_tip_dia(_do) / 2)
          echo(str(
            "WARNING DO probe: its face overlaps the sparge ", _sparger_noun, "'s radius and hangs ",
            _over, " mm over it; a galvanic probe reads high with a bubble ",
            "on the membrane and low with none moving past (docs/commissioning.md)"
          ));
      }
    }

  // ----- fit through the mouth during assembly -----
  //
  // The lid is lowered through the neck, so what matters is the maximum width of the printed port;
  // the probes are inserted afterwards through the bore. The bottom of the collet is the widest
  // point.
  for (i = [for (j = [0:_n - 1]) if (head_port_type(_ports[j]) == "probe") j])
    let (
      _tilt = head_probe_tilt(_ports[i], _do_tilt),
      _collet = head_probe_runs(
        head_port_probe(_ports[i]), vessel_opening_diameter, lid_flange_height, _tilt
      )[0],
      _widest = meridian_max_radius(_collet),
      _mouth = vessel_opening_diameter / 2
    ) {
      echo(str(
        "port fit: ", head_port_function(_ports[i]), "'s collet reaches ", _widest,
        " mm from the axis leaning ", _tilt, " deg, and the mouth is ", _mouth, " mm, ",
        _mouth - _widest, " mm to spare on the way in"
      ));

      assert(
        _widest <= _mouth,
        str(
          head_port_function(_ports[i]), "'s collet reaches ", _widest,
          " mm from the axis and the jar's mouth is ", _mouth, " mm, so the lid cannot be lowered past it; ",
          "the lean has to give."
        )
      );
    }

  if (_ring ? len(_sparge_support_angles) > 0 : _vent_tube)
    echo(str(
      "sparge support drilling: ", _ring ? "a support tube" : "air_out's tube", " vents through a hole drilled between ",
      _riser_top_z + lid_thickness, " and ", _riser_top_z - _liquid_surface_z,
      " mm from its top end (past the lid's inner face, short of the culture); nearer the first is better"
    ));

  if (_ring) {
    echo(str(
      "sparge support: ", 1 + len(_sparge_support_angles), " tubes at ",
      concat([_sparge_feed_angle], _sparge_support_angles), " deg; ", _riser_free, " mm of free support tube and ",
      _feed_free, " mm of feed, so a support is ", _riser_k, " N/mm, ", 1 / _riser_k, " mm of sway per newton against ",
      _airlift ? str(sparge_ring_clearance, " mm to the draft tube") : str(_sparge_baffle_gap, " mm to the baffles")
    ));

    if (len(_sparge_support_angles) == 0)
      echo(str(
        "WARNING sparge support: the ring hangs on the feed riser alone; ",
        _sparge_baffle_gap * _hung_k, " N sideways at the ring closes its gap to the baffles"
      ));
  }

  echo(str(
    "sparge riser: ", steel_tube_od(sparge_riser_tube), " x ", steel_tube_id(sparge_riser_tube), " mm tube; the feed is ",
    _sparge_feed_length,
    _ring
      ? str(
        " mm and each support ", _sparge_riser_length, " mm (the feed socket sits ",
        abs(_sparge_socket_top_feed - _sparge_socket_top), " mm ",
        _sparge_socket_top_feed > _sparge_socket_top ? "higher" : "lower", ")"
      )
      : str(
        " mm, each dosing tube ", _dose_length, " mm, open at the upper impeller's centre ",
        _liquid_surface_z - _dose_bottom_z, " mm under the surface",
        _vent_tube ? str(", and air_out's vent ", _sparge_riser_length, " mm") : ""
      ),
    "; ", sparge_riser_proud, " mm proud of its port, ",
    _sparge_feed_depth, " mm inside the feed socket, ",
    head_port_bore_radius(head_ports_for(vessel_opening_diameter)[head_sparge_feed_port(vessel_opening_diameter)]) * 2 - steel_tube_od(sparge_riser_tube),
    " mm of slack through the port's bore"
  ));

  assert(
    _riser_seal_stretch >= 0 && _riser_seal_stretch <= 0.05,
    str(
      "sparge riser seal: a ", oring_name(tube_port_riser_oring), " ring on a ",
      steel_tube_od(sparge_riser_tube), " mm tube is ", _riser_seal_stretch * 100,
      "% of stretch, outside the 0-5% a rod seal takes"
    )
  );

  echo(str(
    "sparge riser seal: ", oring_name(tube_port_riser_oring), " (", oring_part_number(tube_port_riser_oring),
    ") in each of ", 1 + len(_sparge_support_ports) + (_sampler ? 1 : 0), " ports, at ", _riser_seal_stretch * 100,
    "% stretch and ", _riser_seal_squeeze * 100, "% squeeze; without it each port is a ",
    PI / 4 * (pow(_riser_port_bore, 2) - pow(steel_tube_od(sparge_riser_tube), 2)),
    " mm2 hole into the headspace"
  ));

  if (len(_dosing_ports) > 0)
    echo(str(
      "dosing: ", peri_pump_name(head_dosing_pump), " pulls ",
      _dosing_tube_id, " x ", peri_pump_tube_outer_diameter(head_dosing_pump), " mm tube over ",
      len(_dosing_ports), len(_dosing_ports) == 1 ? " riser of " : " risers of ", _riser_od, " mm, ", _riser_od - _dosing_tube_id,
      " mm of interference over ", sparge_riser_proud, " mm of stub"
    ));

  if (len(_dosing_ports) > 0 && _dosing_tube_id >= _riser_od)
    echo(str(
      "WARNING dosing: a ", _dosing_tube_id, " mm bore over a ", _riser_od,
      " mm riser is loose, and nothing else holds a dosing line on"
    ));

  echo(str(
    "sparge tube stock: ", steel_tube_part_number(sparge_riser_tube), ", ",
    steel_tube_material(sparge_riser_tube), " ", steel_tube_construction(sparge_riser_tube),
    ", ", steel_tube_temper(sparge_riser_tube), " temper; cut 1 x ", _sparge_feed_length,
    " mm",
    _dose_open_n > 0 ? str(" and ", _dose_open_n, " x ", _dose_length, " mm") : "",
    len(_sparge_others) > _dose_open_n ? str(" and ", len(_sparge_others) - _dose_open_n, " x ", _sparge_riser_length, " mm") : "",
    _sampler ? str(" and 1 x ", _sampler_riser_cut, " mm for the sampler") : "",
    sparge_humidifier
      ? str(" and 1 x ", head_humidifier_dip_length(), " and 1 x ", head_humidifier_outlet_length(), " mm for the humidifier")
      : "",
    " = ", _riser_total, " mm",
    is_undef(_riser_stock)
      ? ", longer than any stock length"
      : str(" from a ", _riser_stock, " mm length, leaving ", _riser_stock - _riser_total, " mm spare")
  ));

  echo(str(
    "sparge back-pressure: ", _sparge_submergence, " mm of culture over the ", _sparger_noun, " is ",
    _sparge_submergence / 1000 * stirred_tank_medium_density() * 9.81,
    " Pa, plus ", stirred_tank_capillary_pressure(sparge_hole_diameter),
    " Pa of capillary = ", _sparge_submergence / 1000 * stirred_tank_medium_density() * 9.81
    + stirred_tank_capillary_pressure(sparge_hole_diameter),
    " Pa the gas supply has to beat before anything bubbles"
  ));

  if (sparge_humidifier) {
    _hum = sparge_humidifier_bottle;
    _hum_neck = iso4796_finish_bore(iso4796_finish(_hum));
    _hum_brim = iso4796_volume_below(_hum, iso4796_height(_hum));
    _hum_bore = steel_tube_id(sparge_riser_tube);
    assert(
      gl_port_cap_port_offset() + steel_tube_od(sparge_riser_tube) / 2 <= _hum_neck / 2,
      str(
        "gas humidifier: the cap's ports are ", gl_port_cap_port_offset(), " mm off the axis, so a ",
        steel_tube_od(sparge_riser_tube), " mm dip tube cannot pass the ", _hum_neck, " mm neck of ", iso4796_name(_hum)
      )
    );
    assert(
      sparge_humidifier_fill <= _hum_brim,
      str("gas humidifier: ", sparge_humidifier_fill, " mL of water is more than ", iso4796_name(_hum), " holds to its rim, ", _hum_brim, " mL")
    );
    echo(str(
      "gas humidifier: ", iso4796_name(_hum), " under the ", iso4796_finish_name(iso4796_finish(_hum)),
      " port cap, between the filter and the riser; cut the dip tube ", head_humidifier_dip_length(),
      " mm, from ", sparge_riser_proud, " mm proud of its port to ", sparge_humidifier_tube_clearance,
      " mm off the floor, and the outlet stub ", head_humidifier_outlet_length(), " mm, to the underside of the top; ",
      sparge_humidifier_fill, " mL of water stands ", head_humidifier_depth(), " mm over the tube's end, under ",
      -(head_humidifier_base_z() + head_humidifier_level()), " mm of gas space, so the gas pays ",
      max(0, head_humidifier_depth()) / 1000 * stirred_tank_medium_density() * 9.81, " Pa of water, ",
      stirred_tank_capillary_pressure(_hum_bore), " Pa to form a bubble on the ", _hum_bore, " mm bore and ",
      gas_tube_pressure_drop(_gas_band[1], _hum_bore, head_humidifier_dip_length() + head_humidifier_outlet_length()),
      " Pa along both tubes at ", _gas_band[1], " L/min"
    ));
    if (head_humidifier_depth() <= 0)
      echo(str(
        "WARNING gas humidifier: ", sparge_humidifier_fill, " mL does not reach the dip tube's end, so the gas passes over the water"
      ));
  } else {
    echo("gas humidifier: none; the filter feeds the riser");
  }

  echo(str(
    "gas line losses: filter ", _gas_filter_drop, " Pa (", gas_filter_drop_slope(sparge_inlet_filter),
    " kPa per L/min, an upper bound from the bench), check valve ", _gas_check_valve_drop,
    " Pa (", check_valve_cracking(sparge_check_valve), " to crack), ",
    sparge_humidifier ? str("humidifier ", _gas_humidifier_drop, " Pa ") : "", "and riser ", _gas_riser_drop,
    " Pa at ", _gas_band[1], " L/min, on top of the vessel's ", _gas_vessel_pressure,
    " and ", _gas_outlet_drop, " Pa on the way back out (",
    _coil ? str("the coil condenser's ", condenser_coil_outlet_bore(), " mm outlet")
      : str("the vent slot and up to ", _gas_vent_length, " mm of tube"),
    is_undef(sparge_outlet_filter) ? ")" : ", and the outlet filter)",
    "; the pump beats ", _gas_back_pressure, " Pa, and the filter alone is ",
    _gas_filter_drop / _gas_vessel_pressure, "x the vessel"
  ));

  // If the line pressure exceeds what the pump delivers, the throttle has nothing to drop; the
  // throttle warning reports this.
  echo(str(
    "gas supply: ", air_pump_name(head_air_pump), " settles at ", _gas_ceiling_flow,
    " L/min against this line, where ", _gas_band[1], " L/min is wanted, ",
    _gas_throttle_drop > 0
      ? str(
        "so a throttle has to drop ", _gas_throttle_drop, " Pa on top of the line's own (not the ",
        gas_pump_flow(_gas_free_flow, _gas_dead_head, _gas_back_pressure),
        " L/min a back pressure held at the design point suggests)"
      )
      : "so there is nothing for a throttle to drop"
  ));

  // A line pressure above what the pump delivers gives a negative budget, which no filter can meet.
  echo(
    is_undef(sparge_outlet_filter)
      ? _gas_outlet_budget <= 0
        ? str(
          "gas exhaust: nothing filters the way out; the headspace vents through ", _coil ? "the coil condenser" : "a support tube", " to the room, ",
          "and no outlet filter fits, because the line already beats the pump at ", _gas_band[1],
          " L/min; see the throttle warning"
        )
        : str(
        "gas exhaust: nothing filters the way out; the headspace vents through ", _coil ? "the coil condenser" : "a support tube", " to the room. ",
        "An outlet filter may cost at most ", _gas_outlet_budget, " kPa per L/min before ", _gas_band[1],
        " L/min stops being reachable, ", _gas_outlet_budget / gas_filter_drop_slope(sparge_inlet_filter),
        " of what the inlet filter costs"
      )
      : str(
        "gas exhaust: an outlet filter at ", gas_filter_drop_slope(sparge_outlet_filter),
        " kPa per L/min is in the line, against a budget of ", _gas_outlet_budget,
        " before ", _gas_band[1], " L/min stops being reachable"
      )
  );

  // Only where there is pressure headroom; a line pressure above what the pump delivers gives a
  // negative budget. With the condenser there is no slot, because the port has no tube.
  if (!_coil && len(_sparge_support_angles) > 0)
    echo(
      _gas_outlet_budget <= 0
        ? str(
          "gas exhaust slot: air_out's hand-cut vent has no size to meet, because the line already beats the pump at ",
          _gas_band[1], " L/min; see the throttle warning"
        )
        : str(
          "gas exhaust slot: a slot of the tube's own ", _vent_bore_area, " mm2 bore costs ", _vent_slot_drop,
          " Pa at ", _gas_band[1], " L/min, and the tube above it ", _vent_tube_drop[0], "-", _vent_tube_drop[1],
          " Pa over the ", _vent_run[0], "-", _vent_run[1], " mm drilling window, together ",
          (_vent_slot_drop + _vent_tube_drop[0]) / _vent_budget_pa * 100, "-",
          (_vent_slot_drop + _vent_tube_drop[1]) / _vent_budget_pa * 100, "% of the ", _vent_budget_pa,
          " Pa the exhaust has to spend; file past ", _vent_min_area, " mm2 (a ", _vent_min_diameter,
          " mm round hole), which the bore clears ", _vent_bore_area / _vent_min_area, "x over"
        )
    );

  if (_sampler) {
    assert(
      lid_thickness == _sampler_fig[0],
      str("The sampler's pin is cut for a ", _sampler_fig[0], " mm panel and this lid is ", lid_thickness, " mm.")
    );
    echo(str(
      "sampler: on port ", _sampler_i, " at ", _sampler_i * 360 / _n, " deg, its face ", _sampler_fig[1],
      " mm over the lid; its dip tube is the port's riser, cut ", _sampler_riser_cut, " mm to end open at the culture's mid-depth, ",
      _liquid_height / 2, " mm under its surface; the clear tube is cut ",
      _sampler_fig[3], " mm"
    ));
  }

  if (_coil) {
    _cond_i = head_port_index(vessel_opening_diameter, "air_out");
    assert(!is_undef(_cond_i), "The coil condenser takes air_out's port, and this lid has none.");
    _cond_iface = head_port_interface(_ports[_cond_i]);
    echo(str(
      "condenser: the coil, its body air_out's pin at ", _cond_i * 360 / _n, " deg, its rim ",
      condenser_coil_rim_top_z(_cond_iface), " mm over the lid; air_out carries no tube, and the exhaust leaves through its ",
      condenser_coil_outlet_bore(), " mm outlet at ", _gas_outlet_drop, " Pa at ", _gas_band[1], " L/min"
    ));
    condenser_coil_report(_cond_iface, aluminum_tube_od(condenser_coil_tube));
  }

  if (_gas_throttle_drop > 0) {
    _gas_valve_cv = gas_valve_cv(_gas_band[1], _gas_throttle_drop, _gas_back_pressure);

    echo(str(
      "gas throttle: a valve of Cv ", _gas_valve_cv, " passes ", _gas_band[1], " L/min at that drop; ",
      gas_meter_has_valve(sparge_flow_meter)
        ? str("the ", gas_meter_name(sparge_flow_meter), "'s own valve, ahead of its float, drops it")
        : "sold Cv should be 2-4x it so the setting sits mid-travel"
    ));
  } else {
    echo(str(
      "WARNING gas throttle: nothing for a valve to do; the line already costs ", _gas_back_pressure,
      " Pa where the pump needs ", gas_pump_back_pressure_for(_gas_free_flow, _gas_dead_head, _gas_band[1]),
      " Pa to settle at ", _gas_band[1], " L/min, so it settles at ", _gas_ceiling_flow, " instead"
    ));
  }

  // The band in the meter's unit, and its accuracy as a share of each end of the band.
  _meter_unit = gas_meter_unit(sparge_flow_meter);
  _meter_per = gas_meter_lpm_per_unit(sparge_flow_meter);
  _meter_lpm = gas_meter_scale_lpm(sparge_flow_meter);
  _meter_error = gas_meter_accuracy(sparge_flow_meter) * _meter_lpm[1];
  echo(str(
    "gas metering: ", sparge_vvm_band[0], "-", sparge_vvm_band[1], " vvm on ", _culture_volume,
    " L is ", _gas_band[0], "-", _gas_band[1], " L/min",
    _meter_per == 1 ? "" : str(" (", _gas_band[0] / _meter_per, "-", _gas_band[1] / _meter_per, " ", _meter_unit, ")"),
    "; the ", gas_meter_name(sparge_flow_meter), " reads ", gas_meter_scale(sparge_flow_meter)[0], "-",
    gas_meter_scale(sparge_flow_meter)[1], " ", _meter_unit,
    _meter_per == 1 ? "" : str(" (", _meter_lpm[0], "-", _meter_lpm[1], " L/min)"),
    ", to +/-", gas_meter_accuracy(sparge_flow_meter) * 100, "% of its ", gas_meter_scale(sparge_flow_meter)[1], " ",
    _meter_unit, " full scale: ", _meter_error, " L/min, ", _meter_error / _gas_band[1] * 100, "-",
    _meter_error / _gas_band[0] * 100, "% of the band's ends"
  ));
  if (_gas_band[0] < _meter_lpm[0] || _gas_band[1] > _meter_lpm[1])
    echo(str(
      "WARNING gas metering: ", _gas_band[0], "-", _gas_band[1], " L/min runs off the ",
      gas_meter_name(sparge_flow_meter), "'s ", _meter_lpm[0], "-", _meter_lpm[1], " L/min scale"
    ));

  // The pump's published figures, checked for consistency
  if (gas_pump_implied_efficiency(_gas_free_flow, _gas_dead_head, air_pump_power(head_air_pump)) > 0.5)
    echo(str(
      "gas supply: ", air_pump_name(head_air_pump), "'s free flow and dead head cannot be simultaneous, together ",
      gas_pump_implied_efficiency(_gas_free_flow, _gas_dead_head, air_pump_power(head_air_pump)) * 100,
      "% of its electrical input; they are read as the ends of its curve"
    ));

  if (_shaft_drive && len(_drive_speeds) > 0)
    for (i = [0, 1]) {
      echo(str(
        "gas against the ", i == 0 ? "lower" : "upper", " impeller: ", impeller_name(_impeller_types[i]), ", ",
        impeller_pumping(_impeller_types[i]), ", needs ", stirred_tank_gas_power_ratio(impeller_pumping(_impeller_types[i])),
        "x the gas stream's power to hold its flow pattern, which caps aeration at ",
        [for (j = [0:len(_drive_speeds) - 1]) str(_gas_ceilings[j][i] * 60000 / _culture_volume, " vvm at ", _drive_speeds[j][1], " rpm")],
        "; it holds ", _design_vvm, " vvm down to ", _gas_hold_rpm[i], " rpm"
      ));
      if (!is_undef(_run_rpm)) echo(str(
        "gas at the run point: at ", _run_rpm, " rpm the ", i == 0 ? "lower" : "upper",
        _gas_hold_rpm[i] > _run_rpm
          ? str(" impeller is below the ", _gas_hold_rpm[i], " rpm it needs to hold ", _design_vvm, " vvm, so the gas and the turbines share the mixing")
          : str(" impeller holds its flow pattern against ", _design_vvm, " vvm, which it does down to ", _gas_hold_rpm[i], " rpm")
      ));
      if (_gas_hold_rpm[i] > min([for (s = _drive_speeds) s[1]]))
        echo(str(
          "WARNING gas: below ", _gas_hold_rpm[i], " rpm the ", i == 0 ? "lower" : "upper", " impeller's flow pattern gives way to ",
          _design_vvm, " vvm of gas, and the drive's rated speed is ", min([for (s = _drive_speeds) s[1]]), " rpm"
        ));
    }

  assert(
    steel_tube_od(sparge_riser_tube) <= head_port_bore_radius(head_ports_for(vessel_opening_diameter)[head_sparge_feed_port(vessel_opening_diameter)]) * 2,
    str(
      "Sparge riser is ", steel_tube_od(sparge_riser_tube), " mm across but the air_in port bores ",
      head_port_bore_radius(head_ports_for(vessel_opening_diameter)[head_sparge_feed_port(vessel_opening_diameter)]) * 2, " mm, so it cannot pass through the lid."
    )
  );

  assert(
    _port_gap >= lid_flange_gap,
    str(_n, " ports leave ", _port_gap, " mm between flanges on a ", port_circle_radius * 2, " mm circle; ", lid_flange_gap, " mm is the least this lid keeps between two of them.")
  );

  // The lid wall between bores, as opposed to the clearance between flanges.
  assert(
    _bore_gap >= lid_holes_offset,
    str(_n, " ports leave ", _bore_gap, " mm of lid between neighbouring bores; ", lid_holes_offset, " mm is the least this lid keeps.")
  );

  echo(str(
    "port interfaces: ", _uniform ? str("all ", _n, " ports on ", _iface_names[0]) : str(_iface_names),
    _uniform ? ", so one face o-ring covers the lid and any port takes any function" : ", the smallest each will take on this mouth",
    "; the worst adjacent pair measures ", _port_gap, " mm against a ", lid_flange_gap, " mm floor"
  ));

  echo(str(
    "port layout: ", _n, " ports on a ", port_circle_radius * 2, " mm circle, ",
    2 * port_circle_radius * sin(180 / _n), " mm chord; the full set fits a mouth from ",
    head_port_set_min_mouth(head_port_set_full), " mm (", head_port_set_min_mouth(head_port_set_full, true),
    " uniform std), the reduced set from ", head_port_set_min_mouth(head_port_set_reduced), " mm (",
    head_port_set_min_mouth(head_port_set_reduced, true), " uniform std); this jar's is ", vessel_opening_diameter
  ));

  // The blank flange is the same size as the mount body, so a bearing lid needs the space with
  // either drive.
  assert(
    !_seated || _mount_to_ports >= lid_holes_offset,
    str(
      _shaft_drive ? "Motor mount" : "The bearing blank's flange", " is ", _mount_body_d,
      " mm across and the port flanges reach in to r ",
      port_circle_radius - bayonet_flange_radius(head_widest_interface(_ports)), ", leaving ", _mount_to_ports,
      " mm between them; ", lid_holes_offset, " mm is the least this lid keeps.",
      _shaft_drive ? "" : " A plain lid (lid_center_name in bioreactor.scad, head_lid_center in head.scad) has no blank."
    )
  );

  if (_shaft_drive) {
    echo(str(
      "eccentricity: the mount leaves ", _eccentricity_room, " mm of offset, e/T ", _eccentricity_ratio,
      " against Hall's measured 0.2, worth ", 100 * stirred_tank_eccentric_gain(_eccentricity_ratio),
      "% of the centred blend time on Karcz's up-pumping branch, to an unbaffled vessel (this one carries ",
      _baffle_count, " baffles); extrapolated on ", _karcz_departures
    ));
  }
  assert(
    joint_outer_diameter / 2 >= _post_reach + lid_holes_offset,
    str(
      "Joint bores reach r ", _post_reach, " on a flange of r ", joint_outer_diameter / 2,
      "; ", lid_holes_offset, " mm is the least this lid keeps."
    )
  );

  echo(str(
    "lid gasket: cut ", _gasket_ir * 2, " x ", _gasket_or * 2, " mm from ",
    gasket_sheet_name(_gasket_sheet), " (", gasket_sheet_thickness(_gasket_sheet),
    " mm), recess ", head_gasket_depth(_gasket_sheet), " mm deep (", lid_gasket_compression * 100, "% squeeze); ",
    gasket_sheet_yield(_gasket_sheet, _gasket_or * 2), " per ",
    gasket_sheet_size(_gasket_sheet)[0], " x ", gasket_sheet_size(_gasket_sheet)[1], " mm sheet"
  ));

  // The actual gasket contact.
  echo(str(
    "lid lip: ",
    head_lip_is_flat(lip_arc_radius)
      ? str("ground flat, ", _gasket_rim, " mm of land once both margins are taken")
      : str(
        "crowned on a ", lip_arc_radius, " mm arc standing ", 2 * lip_arc_radius - vessel_wall_thickness,
        " mm proud of the wall, so the gasket covers the lip and the crown sinks ", head_gasket_travel(_gasket_sheet), " mm into it"
      ),
    "; ", _gasket_w, " mm of gasket, ", _lip_band, " mm of contact"
  ));

  // The only load in the reactor, over the contact band. Reported, because the modulus is
  // correlated from hardness (utils/elastomer.scad).
  echo(str(
    "lid gasket load: ", _lip_band, " mm of contact, ", _gasket_force, " N to hold ",
    lid_gasket_compression * 100, "% squeeze, ",
    gasket_seat_stress(
      gasket_sheet_shore_a(_gasket_sheet), _lip_band,
      gasket_sheet_thickness(_gasket_sheet), lid_gasket_compression
    ), " MPa on the glass"
  ));

  if (_gasket_w < lid_gasket_width_min)
    echo(str(
      "WARNING lid gasket: ", _gasket_w, " mm wide, under the ", lid_gasket_width_min,
      " mm this lid wants; fiddly to cut and may not stay in its recess"
    ));

  if (_gasket_rim > lid_gasket_width_max)
    echo(str(
      "lid gasket: rim offers ", _gasket_rim, " mm but the gasket is held to ", lid_gasket_width_max,
      " mm; the whole rim would cost ",
      gasket_seating_force(
        gasket_sheet_shore_a(_gasket_sheet), _gasket_rim,
        gasket_sheet_thickness(_gasket_sheet), 2 * _gasket_ir + _gasket_rim,
        lid_gasket_compression
      ), " N instead of ", _gasket_force
    ));

  echo(str(
    is_undef(_plug_ring)
      ? str("plug o-ring: no registered ring suits this mouth; ")
      : str("plug o-ring: ", oring_name(_plug_ring), " at ", _plug_stretch * 100, "% stretch; "),
    "the groove takes ID ", _ring_id, " mm down to ", _ring_id / 1.05, " mm (0-5% stretch)"
  ));

  assert(
    !is_undef(_plug_ring),
    str(
      "No registered o-ring suits a ", vessel_opening_diameter, " mm mouth. Its groove wants a ring of ",
      _ring_id / 1.05, " to ", _ring_id, " mm free ID on a ", _plug_cord_nominal,
      " mm cord; register one in bayonet-port-scad's purchased/orings.scad."
    )
  );

  assert(
    _gasket_or > _gasket_ir,
    str("Gasket land margin of ", lid_gasket_land_margin, " mm leaves no gasket on a ", vessel_wall_thickness, " mm rim.")
  );

  assert(
    _gasket_ir > head_lid_plug_diameter(vessel_opening_diameter) / 2,
    "Gasket recess reaches inside the plug, so it would open into the vessel rather than seat on the rim."
  );

  assert(
    head_gasket_depth(_gasket_sheet) < lid_flange_height,
    str("Gasket recess is ", head_gasket_depth(_gasket_sheet), " mm deep in a ", lid_flange_height, " mm flange.")
  );

  assert(
    head_gasket_depth(_gasket_sheet) > 0,
    str("Gasket recess is ", head_gasket_depth(_gasket_sheet), " mm deep at ", lid_gasket_compression * 100, "% squeeze.")
  );

  // the groove is sized from the bore, so a thicker cord moves it inward toward the port bores
  assert(
    _groove_r - (port_circle_radius + bayonet_lock_bore_radius(head_widest_interface(_ports))) >= lid_holes_offset,
    str(
      "A ", oring_cross_section(_plug_ring), " mm cord puts the plug groove at r ", _groove_r, ", leaving ",
      _groove_r - (port_circle_radius + bayonet_lock_bore_radius(head_widest_interface(_ports))),
      " mm to the port bores; ", lid_holes_offset, " mm is the least this lid keeps."
    )
  );

  assert(
    _groove_w < lid_plug_height,
    str("Plug o-ring groove is ", _groove_w, " mm wide and the plug is only ", lid_plug_height, " mm.")
  );

  // The same range the derivation selects with, applied to whatever ring is fitted; a designated
  // ring is checked, not trusted.
  assert(
    is_undef(_plug_ring) || (_plug_stretch >= 0 && _plug_stretch <= 0.05),
    str(
      "The plug o-ring ", oring_name(_plug_ring), " sits at ", _plug_stretch * 100,
      "% stretch on this mouth; the band is 0 to 5. Leave plug_oring_name at \"auto\" (lid_plug_oring at undef in head.scad) to pick one inside it."
    )
  );

  assert(
    _plug_fill <= 0.90,
    str("The plug o-ring fills ", _plug_fill * 100, "% of its gland; over 90 leaves the squeeze nowhere to go.")
  );

  assert(
    _plug_containment >= 0.75,
    str("Only ", _plug_containment * 100, "% of the plug o-ring's section sits inside its groove; under 75 it rolls out.")
  );

  assert(
    !is_undef(bayonet_pin_angles(head_widest_interface(_ports))),
    "head: needs bayonet-lock-scad >= 0.11.0, for pin_angles and the keying functions"
  );

  assert(
    len(_unkeyed_at) == 0,
    str(
      "These ports carry an orientation on an unkeyed interface, so each would come to rest at one ",
      "of its seatings rather than where it is drawn: ", _unkeyed_detail, ". Key the interface."
    )
  );

  assert(
    len(_baffle_at) == 0 || _baffle_at == [for (k = [0:len(_baffle_at) - 1]) _baffle_at[0] + k * _n / len(_baffle_at)],
    str("Baffles must come out equally spaced, but ", len(_baffle_at), " of them sit at ", _baffle_at, " of ", _n, " holes.")
  );

  assert(
    _baffle_length <= baffle_max_length,
    str("Baffle is ", _baffle_length, " mm long and would reach the glass under it; ", baffle_max_length, " mm is the most that clears it.")
  );

  assert(
    !_has_baffles
    || port_circle_radius + _baffle_width / 2 <= vessel_opening_diameter / 2 - baffle_neck_clearance,
    str("Baffle reaches ", port_circle_radius + _baffle_width / 2, " mm out, past the ", vessel_opening_diameter / 2 - baffle_neck_clearance, " mm the jar's neck allows.")
  );

  // ===== geometry =====

  // Exploded view: the lid stays in place and each part moves k steps of `explode` along the axis,
  // up for parts fitted from above and down for parts fitted from below, in assembly order. It is a
  // drawing aid only: at 0 it moves nothing, and no export or check uses it.
  module _exploded(k) {
    // no transform at all when assembled: even a zero translate shifts the preview pixels
    if (explode == 0)
      children();
    else
      translate([0, 0, k * explode])
        children();
  }

  // One tube through a port: a sparger tube, carrying gas or only load, or an open dosing tube. top
  // is the top of its socket and depth is how far it goes in, so an open tube is placed by its
  // bottom end.
  module _sparge_tube(top, length, depth = sparge_socket_depth) {
    translate([port_circle_radius, 0, top - depth])
      difference() {
        cylinder(h=length, d=steel_tube_od(sparge_riser_tube));
        translate([0, 0, -z_fight])
          cylinder(h=length + 2 * z_fight, d=steel_tube_id(sparge_riser_tube));
      }
  }

  color("grey") {
    if (render_sparge_tubes || render_all)
      rotate([0, 0, _sparge_feed_angle])
        _sparge_tube(_sparge_socket_top_feed, _sparge_feed_length, _sparge_feed_depth);
    for (t = _sparge_others)
      rotate([0, 0, t[1]])
        if (t[3] && (render_dose_tubes || render_all))
          _sparge_tube(_dose_bottom_z, t[2], 0);
        else if (!t[3] && (render_sparge_tubes || render_all))
          _sparge_tube(_sparge_socket_top, t[2]);
    // the sampler dip tube, from its open end at mid-depth up into the sampler base
    if (_sampler && (render_sparge_tubes || render_all))
      rotate([0, 0, _sampler_i * 360 / _n])
        _sparge_tube(_liquid_surface_z - _liquid_height / 2, _sampler_riser_cut, 0);
  }

  if ((render_sparger || render_all) && !_ring && !_loop)
    color(prints2_color)
      rotate([0, 0, _sparge_feed_angle])
        translate([port_circle_radius, 0, _floor_z + _cap_z])
          rotate([0, 0, 180])
            sparge_arm(
              reach=_cap_reach,
              holes=_cap_holes,
              hole_diameter=sparge_hole_diameter,
              tube=sparge_tube(),
              bore=sparge_bore(),
              section_facets=sparge_tube_facets,
              feed_bore=sparge_feed_bore,
              feed_height=_sparge_feed_depth,
              socket_chamfer=sparge_socket_chamfer,
              plug_tap_radius=set_screw_tap_radius(sparge_plug_screw),
              socket_boss=_sparge_cap_boss,
              screw_tap_radius=set_screw_tap_radius(sparge_plug_screw),
              feed_bore_bottom=_sparge_feed_bottom
            );

  if ((render_sparger || render_all) && _loop)
    color(prints2_color)
      translate([0, 0, _floor_z + _cap_z])
        rotate([0, 0, _sparge_feed_angle])
        sparge_loop(
          radius=_sparge_loop_radius,
          feed_radius=port_circle_radius,
          sweep=sparge_loop_sweep,
          holes=sparge_loop_hole_count,
          hole_diameter=sparge_hole_diameter,
          tube=sparge_tube(),
          bore=sparge_bore(),
          section_facets=sparge_tube_facets,
          feed_bore=sparge_feed_bore,
          feed_height=_sparge_feed_depth,
          socket_chamfer=sparge_socket_chamfer,
          plug_tap_radius=set_screw_tap_radius(sparge_plug_screw),
          socket_boss=_sparge_cap_boss,
          screw_tap_radius=set_screw_tap_radius(sparge_plug_screw),
          feed_bore_bottom=_sparge_feed_bottom
        );

  if ((render_sparger || render_all) && _ring)
    color(prints2_color)
      translate([0, 0, _sparge_ring_top_z])
        sparger(
          radii=_sparge_radii,
          holes=_sparge_holes,
          hole_diameter=sparge_hole_diameter,
          tube=sparge_tube(),
          bore=sparge_bore(),
          section_facets=sparge_tube_facets,
          spoke_angles=sparge_ring_count > 1 ? _sparge_support_angles : [],
          feed_angle=_sparge_feed_angle,
          feed_radius=port_circle_radius,
          feed_bore=sparge_feed_bore,
          feed_height=sparge_socket_depth,
          feed_wall=sparge_wall,
          socket_chamfer=sparge_socket_chamfer,
          support_angles=_sparge_support_angles,
          split_angle=sparge_split_angle,
          plug_tap_radius=set_screw_tap_radius(sparge_plug_screw)
        );

  // Every lock in the lid bores; the bore is bayonet_port_hole_fudge narrower, so they union.
  module lid_locks() {
    for (i = [0:_n - 1])
      head_port_at(i, vessel_opening_diameter)
        bayonet_port(type=head_port_interface(_ports[i]), part="lock", panel_thickness=lid_thickness);
  }

  // The lid: the blank, pocketed and bored, with its locks, as one printed piece.
  if (render_lid || render_all) {
    color(prints2_color)
      union() {
        rotate([0, 180, 0])
          lid_pocketed(lid_flange_height, vessel_outer_diameter, vessel_opening_diameter, vessel_wall_thickness, joint_outer_diameter, post_pts, post_hole_diameter, shaft_diameter(_shaft), _build_plug_oring, _gasket_sheet, lip_arc_radius, _mount_body_d, _seated);
        lid_locks();
      }
  }

  // the locks alone, to show the channels hidden in the assembled lid
  if (render_bayonet_lock && !(render_lid || render_all)) {
    color(prints2_color)
      lid_locks();
  }

  // The culture, revolved from the same clipped profile that vessel_profile_litres() integrates.
  // The profile is in the jar frame, so it is moved down by the full stack height.
  if (render_culture)
    color("DarkSeaGreen", 0.35)
      translate([0, 0, -(vessel_internal_height + vessel_punt_height + vessel_wall_thickness + lid_flange_height)])
        rotate_extrude($fn=64)
          polygon(
            concat(
              vessel_profile_below(vessel_profile, _floor_y + _liquid_height),
              [[0, _floor_y + _liquid_height]]
            )
          );

  // The templates used to cut the rim gasket, sized from the gasket, at the gasket plane.
  if (render_gasket_cutter)
    translate([0, 0, -lid_flange_height - (gasket_sheet_thickness(_gasket_sheet) - head_gasket_depth(_gasket_sheet))])
      gasket_cutter(_gasket_ir * 2, _gasket_or * 2, gasket_sheet_thickness(_gasket_sheet), part=gasket_cutter_part_to_render);

  // The EPDM parts, each at its free size on its installed diameter, so it overlaps the surface it
  // seals against by its squeeze.
  if (render_seals || render_all) {
    // rim gasket, protruding from the flange by the amount the recess compresses
    _exploded(-1)
      translate([0, 0, -lid_flange_height - (gasket_sheet_thickness(_gasket_sheet) - head_gasket_depth(_gasket_sheet))])
        sheet_gasket(_gasket_ir * 2, _gasket_or * 2, gasket_sheet_thickness(_gasket_sheet));

    // plug o-ring, stretched onto its groove and reaching past the plug into the glass
    _exploded(-1)
      translate([0, 0, -lid_flange_height - lid_plug_height / 2])
        oring(_plug_ring, id=_ring_id);

    // port o-rings, at free size, on the groove floor
    for (i = [0:_n - 1])
      let (_pi = head_port_interface(_ports[i]))
        _exploded(0.5)
          head_port_at(i, vessel_opening_diameter)
            translate([0, 0, bayonet_gland_depth(_pi) - bayonet_oring_cs_diameter(_pi) / 2])
              oring(bayonet_oring(_pi));

    // the pocket seal, on the bearing OD or the blank boss; the lid extends downward from z 0
    if (_seated)
      _exploded(0.5)
        translate([0, 0, -head_bearing_gland_z()])
          oring(bearing_oring);

    // the rod seal on each riser, in the groove that holds it captive
    for (i = [0:_n - 1])
      if (head_port_carries_riser(_ports[i]))
        head_port_at(i, vessel_opening_diameter)
          translate([0, 0, bayonet_bore_gland_centre(tube_port_riser_oring, lid_thickness)])
            oring(tube_port_riser_oring);
  }

  // Port pin halves, in the lock datum; port_position rotates each between locked and entry.
  if (port_to_render != "" || render_tube_pinlock || render_probe_pinlock || render_thermocouple_pinlock || render_baffle_pinlock || render_all) {
    for (i = [0:_n - 1]) {
      _port = _ports[i];
      _type = head_port_type(_port);
      _port_turn = (port_position == "entry")
        ? bayonet_entry_rotation(head_port_interface(_port))
        : 0;
      // naming one port selects it, regardless of the type flags
      _show = (port_to_render != "")
        ? port_to_render == head_port_export_name(_ports, i)
        : render_all || (_type == "tube" && render_tube_pinlock) || (_type == "probe" && render_probe_pinlock) || (_type == "thermocouple" && render_thermocouple_pinlock) || (_type == "baffle" && render_baffle_pinlock);

      // with the condenser, the air_out pin is the condenser body
      if (_show && !(_coil && head_port_function(_port) == "air_out"))
        color(prints1_color)
          _exploded(1)
          head_port_at(i, vessel_opening_diameter)
            rotate([0, 0, _port_turn])
              head_port(_port, lid_thickness, _baffle_width, _baffle_length, _baffle_segments, _do_tilt);
    }
  }

  // The coil condenser in place on air_out, or one of its parts alone at the origin, in print
  // orientation. In place it rotates with port_position, like the pins.
  if (_coil && (render_condenser || render_all)) {
    _cond_i = head_port_index(vessel_opening_diameter, "air_out");
    _cond_iface = head_port_interface(_ports[_cond_i]);
    if (condenser_part_to_render == "assembly" || render_all)
      color(prints1_color)
        _exploded(1)
        head_port_at(_cond_i, vessel_opening_diameter)
          rotate([0, 0, port_position == "entry" ? bayonet_entry_rotation(_cond_iface) : 0])
            condenser_coil_assembly(_cond_iface, aluminum_tube_od(condenser_coil_tube), condenser_coil_end_seal);
    else
      condenser_coil_part(condenser_part_to_render, _cond_iface, aluminum_tube_od(condenser_coil_tube), condenser_coil_end_seal);
  }

  // The sampler on its port, or one of its prints alone at the origin. With render_all its base is
  // already drawn as the port pin. In place it rotates with port_position, like the pins.
  _sampler_turn = _sampler && port_position == "entry"
    ? bayonet_entry_rotation(head_port_interface(_ports[_sampler_i]))
    : 0;
  if (_sampler && (render_sampler || render_all)) {
    if (render_all)
      _exploded(2) head_port_at(_sampler_i, vessel_opening_diameter) rotate([0, 0, _sampler_turn]) {
        sampler_with_bought(top_only=true);
      }
    else if (sampler_part_to_render == "assembly")
      _exploded(1) head_port_at(_sampler_i, vessel_opening_diameter) rotate([0, 0, _sampler_turn]) {
        sampler_with_bought();
      }
    else
      sampler_print(sampler_part_to_render);
  }

  // A blank for the named interface, at the origin; it closes any empty port of that size.
  if (blank_port_to_render != "") {
    _blank_iface = [for (p = _ports) if (bayonet_name(head_port_interface(p)) == blank_port_to_render) head_port_interface(p)];
    assert(
      len(_blank_iface) > 0,
      str("No port on this lid is on the \"", blank_port_to_render, "\" interface, so there is nothing for a blank to close.")
    );
    color(prints1_color)
      bayonet_port(type=_blank_iface[0], part="pin", panel_thickness=lid_thickness, text_labels=true, label="BLANK");
  }

  // The probes, placed from the same values the port is built from. atlas_probe() draws tip-up
  // from its neck, so it is flipped and raised by its neck height to seat the body.
  if (render_probes || render_all)
    for (i = [for (j = [0:_n - 1]) if (head_port_type(_ports[j]) == "probe") j])
      let (_p = head_port_probe(_ports[i]))
        _exploded(2)
        head_port_at(i, vessel_opening_diameter)
          translate([0, 0, -head_lid_thickness(lid_flange_height)])
            rotate([0, -head_probe_tilt(_ports[i], _do_tilt), 0])
              translate([
                0, 0,
                atlas_probe_neck_height(_p)
                - bayonet_probe_port_collet_drop(_p, probe_port_transition_length),
              ])
                rotate([180, 0, 0])
                  atlas_probe(_p);

  // The thermocouple, screwed into the mount on its port. thermocouple_probe() draws tip-up from
  // the neck, so it is flipped and raised until its tip is at head_thermocouple_depth(), the depth
  // the floor and clearance checks use.
  if (render_probes || render_all)
    for (i = [for (j = [0:_n - 1]) if (head_port_type(_ports[j]) == "thermocouple") j])
      let (
        _p = head_port_probe(_ports[i]),
        _tip_end = thermocouple_probe_neck_height(_p) + thermocouple_probe_flats_height(_p)
        + thermocouple_probe_body_height(_p) + thermocouple_probe_tip_height(_p)
      )
        _exploded(2)
        head_port_at(i, vessel_opening_diameter)
          translate([0, 0, _tip_end - head_thermocouple_depth(_p, head_port_interface(_ports[i]))])
            rotate([180, 0, 0])
              thermocouple_probe(_p);

  // The stir bar, lying on the punt plateau below everything hanging from the lid.
  if (_magnetic && (render_stir_bar || render_all))
    translate([0, 0, -head_punt_top_depth(lid_flange_height, vessel_internal_height) + stir_bar_diameter(_stir_bar) / 2])
      stir_bar(_stir_bar);

  // motor and shaft
  if (_shaft_drive && (render_motor || render_all)) {

    // Motor, flipped so it sits on top of the mount with the gearbox output face flush against it.
    _exploded(8)
    translate([0, 0, motor_mount_height + dc_motor_length(_motor) + gearbox_length(head_gearbox)])
      rotate([0, 180, 0])
        dc_motor(_motor);
  }

  // motor mount; the module does not set a colour, so all three telescoping parts use this one
  if (_shaft_drive && (render_motor_mount || render_all)) {
    // Exploded: one call per piece so each gets its own step (the base on the lid, the stand, the
    // face plate). Assembled: a single call as before, because the coincident faces of the pieces
    // z-fight slightly differently in preview when they are drawn separately.
    for (m = explode == 0
      ? [[motor_mount_part_to_render, 0]]
      : [for (q = [["base_plate", 2], ["middle_stand", 6], ["face_plate", 7]])
          if (motor_mount_part_to_render == "all" || motor_mount_part_to_render == q[0]) q])
    color(prints1_color)
      _exploded(m[1])
      motor_mount(
        height=motor_mount_height,
        body_diameter=_mount_body_d,
        wall_thickness=motor_mount_wall_thickness,
        screws_diameter=gearbox_screw_diameter(head_gearbox),
        base_screw_hole_diameter=head_motor_mount_screw_hole_diameter(),
        shaft_diameter=shaft_diameter(_shaft),
        motor_faceplate_bolt_circle_dia=gearbox_faceplate_bolt_circle_dia(head_gearbox),
        motor_boss_diameter=gearbox_out_boss(head_gearbox)[0],
        coupling_allowance=motor_mount_coupling_allowance,
        facets=motor_mount_facets,
        part_render=m[0]
      );
  }

  // one placement for both halves of the joint, so each screw always lines up with its insert
  module motor_mount_fastener_at() {
    for (i = [0:3])
      rotate([0, 0, i * 90])
        translate([head_motor_mount_screw_radius(_mount_body_d), 0, 0])
          children();
  }

  // Separate flags: the insert stays in the lid, and the screw is removed with the part it holds
  // down (the mount, or the blank in its place).
  if (_seated && (render_motor_mount_inserts || render_all))
    _exploded(0.5)
    motor_mount_fastener_at()
      insert(motor_mount_base_insert);

  if (_seated && (render_motor_mount_screws || render_all))
    _exploded(3)
    motor_mount_fastener_at()
      translate([0, 0, _joint_grip])
        screw(motor_mount_base_screw, screw_length(motor_mount_base_screw, _joint_grip, 0, insert=motor_mount_base_insert));

  // The draft tube in place, feet on the glass. Each foot is as long as the gap under the tube,
  // since the tube bottom is that gap above the highest glass under its wall.
  if (_airlift && (render_draft_tube || render_all))
    color(prints2_color, 0.6)
      translate([0, 0, _tube_floor_z + _tube_bottom])
        draft_tube(
          inner_radius=_tube_inner,
          wall=draft_tube_wall,
          height=_tube_top - _tube_bottom,
          foot_lengths=[for (i = [1:draft_tube_feet]) _tube_gap],
          foot_angles=[for (i = [0:draft_tube_feet - 1]) i * 360 / draft_tube_feet],
          foot_width=draft_tube_foot_width,
          foot_fillet=draft_tube_foot_fillet
        );

  // The wall cage in the floor datum frame, or one print file in print orientation.
  if (_wall && (render_baffle_cage || render_all))
    color(prints2_color)
      if (baffle_cage_in_place(baffle_cage_part_to_render))
        translate([0, 0, _tube_floor_z])
          baffle_cage(_cage_bore, _cage_mouth, wall_baffle_at, _cage_gap, _cage_top, _cage_bottom, _cage_foot, _cage_key, baffle_cage_slide, baffle_cage_part_to_render);
      else
        baffle_cage(_cage_bore, _cage_mouth, wall_baffle_at, _cage_gap, _cage_top, _cage_bottom, _cage_foot, _cage_key, part=baffle_cage_part_to_render);

  if (_blank && (render_bearing_blank || render_all))
    color(prints1_color)
      bearing_blank(
        boss_diameter=bb_diameter(shaft_bearing),
        boss_height=bb_width(shaft_bearing) - bearing_blank_seat,
        pin_diameter=shaft_diameter(_shaft),
        pin_length=head_lid_thickness(lid_flange_height) - bb_width(shaft_bearing) + bearing_blank_seat,
        flange_diameter=_mount_body_d,
        flange_thickness=_joint_grip,
        screw_radius=head_motor_mount_screw_radius(_mount_body_d),
        screw_hole_diameter=head_motor_mount_screw_hole_diameter()
      );

  // The bearing in its pocket; ball_bearing() draws itself centred.
  if (_shaft_drive && (render_bearing || render_all))
    _exploded(1)
    translate([0, 0, -bb_width(shaft_bearing) / 2])
      ball_bearing(shaft_bearing);

  // shaft coupling
  if (_shaft_drive && (render_shaft_coupler || render_all)) {

    // it sits near the top of the stand, so this step places it in the gap below the stand
    _exploded(2.5)
    translate(
      [0, 0, shaft_protrusion + shaft_shaft_coupling_offset / 2]
    )

      shaft_coupling(type=shaft_coupler, colour="MediumBlue");
  }

  // external shaft
  if (_shaft_drive && (render_ext_shaft || render_all)) {

    color("grey")
      _exploded(-1)
      translate([0, 0, -head_punt_top_depth(lid_flange_height, vessel_internal_height) + shaft_jar_punt_clearance])
        cylinder(h=shaft_length(_shaft), d=shaft_diameter(_shaft), center=false);
  }

  // Radial tap holes through the collar, at the screw tap radius, opening into the bore. They are
  // in the collar rather than the hub because above the blades there are no fins at any angle.
  // `height` is the impeller span; the collar sits on top of it.
  module head_impeller_set_screw_holes(height) {
    _r = set_screw_tap_radius(impeller_set_screw) + impeller_set_screw_allow;
    translate([0, 0, height / 2 + impeller_collar_height / 2])
      for (a = impeller_set_screw_at)
        rotate([0, 0, a])
          rotate([0, 90, 0])
            cylinder(r=_r, h=impeller_hub_radius + z_fight, $fn=32);
  }

  // The screws in those holes, placed from the same values, socket outward. On a split impeller
  // they sit in the hub of each half, and the lower half's screws are flipped with it.
  module head_impeller_set_screws(type, height) {
    module _screw_at(a)
      rotate([0, 0, a])
        translate([impeller_hub_radius, 0, 0])
          rotate([0, 90, 0])
            screw(set_screw_screw(impeller_set_screw), set_screw_length(impeller_set_screw));
    if (head_impeller_split(type, impeller_diameter))
      for (flip = [0, 180])
        rotate([flip, 0, 0])
          translate([0, 0, head_impeller_half_screw_z(height)])
            for (a = head_impeller_half_screw_at(type)) _screw_at(a);
    else
      translate([0, 0, height / 2 + impeller_collar_height / 2])
        for (a = impeller_set_screw_at) _screw_at(a);
  }

  // The printed part and its screws at one impeller position, so the mirror below applies to both.
  module head_impeller_assembly(type) {
    if (render_impeller || render_all) head_impeller(type);
    if (render_set_screws || render_all) head_impeller_set_screws(type, head_impeller_span(type, impeller_diameter));
  }

  // One half of a split disc turbine, in print orientation: the joint on z = 0 with the half-disc
  // on it, the blades and hub pointing up, and the screw and pin holes in the hub.
  module head_impeller_half(type) {
    _height = head_impeller_span(type, impeller_diameter);
    color(prints2_color)
      difference() {
        intersection() {
          disc_turbine(
            radius=impeller_radius,
            height=_height,
            fins=impeller_blades(type),
            blade_length=impeller_blade_length_ratio(type) * impeller_diameter,
            disc_radius=impeller_disc_ratio(type) * impeller_diameter / 2,
            disc_thickness=impeller_disc_thickness,
            fin_width=impeller_fin_width,
            center_hub_radius=impeller_hub_radius,
            center_hole_radius=impeller_shaft_hole_radius
          );
          translate([-impeller_diameter, -impeller_diameter, 0])
            cube([2 * impeller_diameter, 2 * impeller_diameter, _height]);
        }
        for (a = head_impeller_half_screw_at(type))
          rotate([0, 0, a])
            translate([0, 0, head_impeller_half_screw_z(_height)])
              rotate([0, 90, 0])
                cylinder(r=set_screw_tap_radius(impeller_set_screw) + impeller_set_screw_allow, h=impeller_hub_radius + z_fight, $fn=32);
        for (a = head_impeller_pin_at())
          rotate([0, 0, a])
            translate([head_impeller_pin_radius(impeller_shaft_hole_radius), 0, -1])
              cylinder(d=impeller_pin_diameter, h=impeller_pin_depth + 1, $fn=24);
      }
  }

  module head_impeller(type) {
    if (head_impeller_split(type, impeller_diameter))
      // the top half alone is the printed part; the assembly flips a second one underneath it
      for (flip = impeller_to_render == "lower_half" || impeller_to_render == "upper_half" ? [0] : [0, 180])
        rotate([flip, 0, 0]) head_impeller_half(type);
    else
      head_impeller_whole(type);
  }

  module head_impeller_whole(type) {
    _height = head_impeller_span(type, impeller_diameter);
    _collar_lead = impeller_collar_height / 10;
    color(prints2_color)
      difference() {
      union() {
        // main impeller body
        if (impeller_is_disc(type))
          disc_turbine(
            radius=impeller_radius,
            height=_height,
            fins=impeller_blades(type),
            blade_length=impeller_blade_length_ratio(type) * impeller_diameter,
            disc_radius=impeller_disc_ratio(type) * impeller_diameter / 2,
            disc_thickness=impeller_disc_thickness,
            fin_width=impeller_fin_width,
            center_hub_radius=impeller_hub_radius,
            center_hole_radius=impeller_shaft_hole_radius,
            center_hole_radius_lower=impeller_shaft_hole_radius - impeller_shaft_draft / 2
          );
        else
          impeller(
            radius=impeller_radius,
            height=_height,
            fins=impeller_blades(type),
            twist=impeller_twist(type),
            fin_width=impeller_fin_width,
            center_hub_radius=impeller_hub_radius,
            center_hole_radius=impeller_shaft_hole_radius,
            center_hole_radius_lower=impeller_shaft_hole_radius - impeller_shaft_draft / 2,
            blade_pitch=impeller_is_twisted(type) ? undef : impeller_blade_angle(type),
            blade_width=impeller_width_ratio(type) * impeller_diameter
          );
        // top ring joining the blade tips, inside the radius; off by default
        if (impeller_tip_ring && !impeller_is_disc(type))
          translate([0, 0, _height / 2 - impeller_fin_width / 2])
            linear_extrude(impeller_fin_width, center=true)
              difference() {
                circle(r=impeller_radius, $fn=64);
                circle(r=impeller_radius - impeller_fin_width, $fn=64);
              }
        // Collar for the set screws, above the blades. It starts inside the body rather than on
        // its face: a collar placed exactly on that face shares it with the hub, and the renderer
        // keeps the shared ring rather than merging the two. For the same reason the collar is
        // added solid and the bore is cut once after the union: if the bore were cut in the
        // collar alone, the hub bore edge would lie on the collar bore wall.
        translate([0, 0, _height / 2 - _collar_lead])
          cylinder(r=impeller_hub_radius, h=impeller_collar_height + _collar_lead, $fn=64);
      }
        head_impeller_set_screw_holes(_height);
        // the bore, from below the buried face of the collar so the cut shares no face with it; a
        // drafted bore is straight over that last short section at its loose end, off by a few
        // hundredths
        translate([0, 0, _height / 2 - 2 * _collar_lead])
          cylinder(r=impeller_shaft_hole_radius, h=impeller_collar_height + 4 * _collar_lead, $fn=64);
      }
  }

  // impellers
  if (_shaft_drive && (render_impeller || render_set_screws || render_all)) {
    translate([0, 0, -head_floor_depth(lid_flange_height, vessel_internal_height, vessel_punt_height) + _impeller_clearance]) {
      if (impeller_to_render != "upper" && impeller_to_render != "upper_half")
        _exploded(-2)
        head_impeller_assembly(head_impeller_lower_type);

      // Mirrored, not flipped, which is what makes the pair pump in opposite directions.
      if (impeller_to_render != "lower" && impeller_to_render != "lower_half")
        _exploded(-1.5)
        translate([0, 0, impeller_spacing])
          mirror([0, 1, 0])
            head_impeller_assembly(head_impeller_upper_type);
    }
  }
}

// ----- standalone preview -----
// Values the assembly chooses; everything below is derived from them as in the assembly.
_preview_flange_height = 8;
_preview_wall_thickness = 37;
_preview_n_rods = 4;
_preview_bolt = M8_hex_screw;

_preview_bolt_circle = frame_bolt_circle_diameter(vessel_diameter(reactor_vessel));
_preview_post_pts = bolt_pattern_pts(
  bolt_post_count(
    _preview_n_rods, screw_radius(_preview_bolt) * 2, _preview_bolt_circle,
    _preview_flange_height, head_gasket_factor()
  ),
  _preview_bolt_circle
);

head(
  vessel=reactor_vessel,
  lid_flange_height=_preview_flange_height,
  joint_outer_diameter=frame_outer_diameter(vessel_diameter(reactor_vessel), _preview_wall_thickness),
  post_pts=_preview_post_pts,
  post_hole_diameter=frame_rod_hole_diameter()
);
