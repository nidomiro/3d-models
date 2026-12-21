// beam-strap-guide
// Guide that sits on top of a wooden beam, between the beam and the sheetrock lying on it.
// A strap (e.g. for gymnastic rings) runs through a tunnel in the guide and around the beam.
// One guide per strap, so each strap can be positioned along the beam individually.
// - The guide is wider than the beam; noses on both sides of the beam hold it in place.
// - Flat top for the sheetrock; inside, the strap runs over a bowed floor, so it glides
//   over a curve instead of two edges.
//
// License: CC BY-SA 4.0 (see repository root LICENSE)
//
// Axes: X = across the beam (strap direction), Y = along the beam, Z = up.
// Z = 0 is the top face of the beam; the flat top of the guide carries the sheetrock.
// All units in mm.

/* [Beam] */
// Thickness of the beam, measured along the strap (across the top face)
beam_thickness = 97;

/* [Strap tunnel] */
// Width of the tunnel along the beam (strap width plus wiggle room)
tunnel_width = 50;
// Height of the tunnel (strap thickness plus room to slide)
tunnel_height = 4;

/* [Guide] */
// Thickness of the floor between beam and strap
floor_thickness = 2.5;
// Thickness of the roof above the tunnel at its highest point (carries the sheetrock)
roof_thickness = 1.6;
// Length of the guide beside the tunnel, at both ends along the beam (carries the noses)
wall = 8;
// Thickness of the noses at both sides of the beam
nose_thickness = 4;
// How far the noses reach down along the side of the beam
nose_depth = 8;
// Play between beam and noses per side
beam_tolerance = 0.3;
// Rounding of the small outer edges
edge_radius = 1;
// Chamfer on the edges that touch the beam
beam_chamfer = 0.8;
// How much higher the strap runs at the center of the beam than at its edges (0 = straight)
bow_height = 2;
// Rounding of the channel edges the strap touches
strap_radius = 2;

/* [Output] */
// true: on its side (end face on the bed), smooth bow and roundings | false: installed orientation
print_orientation = true;

/* [Hidden] */
$fn = 48;
eps = 0.01;
guide_length = 2 * wall + tunnel_width; // along the beam (Y)
// total height above the beam; the roof is thinnest above the highest point of the bow
height = floor_thickness + bow_height + tunnel_height + roof_thickness;
x_start = -(beam_tolerance + nose_thickness);
x_end = beam_thickness + beam_tolerance + nose_thickness;
xi0 = x_start + nose_thickness; // inner face of the noses
xi1 = x_end - nose_thickness;

assert(floor_thickness >= strap_radius,
    "floor_thickness must be at least strap_radius");
assert(wall >= strap_radius + edge_radius,
    "wall must be at least strap_radius + edge_radius");
assert(nose_thickness >= 2 * edge_radius,
    "nose_thickness must be at least 2 * edge_radius");
assert(beam_chamfer < floor_thickness && beam_chamfer < nose_thickness,
    "beam_chamfer must be smaller than floor_thickness and nose_thickness");

// Rounds convex corners only (concave corners, e.g. where the beam fits, stay sharp).
module round_convex(r) {
    offset(r = r) offset(delta = -r) children();
}

// Extrudes a 2D shape in XZ along Y, spanning y0..y0+len.
module extrude_y(y0, len) {
    translate([0, y0 + len, 0]) rotate([90, 0, 0]) linear_extrude(len, convexity = 4) children();
}

// Rounded corner cutter: material corner at the origin, material at x < 0 and y < 0.
module corner_cutter(r) {
    difference() {
        translate([-r, -r]) square([r + eps, r + eps]);
        translate([-r, -r]) circle(r);
    }
}

// XZ profile of the guide: flat top for the sheetrock, a nose on each side of the beam.
module cap_profile() {
    round_convex(edge_radius)
        polygon([
            [x_start, -nose_depth], [x_start, height], [x_end, height],
            [x_end, -nose_depth], [x_end - nose_thickness, -nose_depth],
            [x_end - nose_thickness, 0], [x_start + nose_thickness, 0],
            [x_start + nose_thickness, -nose_depth]
        ]);
}

// Outer body, edges rounded by intersecting with rounded envelopes in XY and YZ.
module body() {
    intersection() {
        extrude_y(0, guide_length) cap_profile();
        // XY envelope: rounds the vertical corners
        translate([0, 0, -nose_depth - eps])
            linear_extrude(nose_depth + height + 2 * eps)
                round_convex(edge_radius)
                    translate([x_start, 0]) square([x_end - x_start, guide_length]);
        // YZ envelope: rounds the edges along X at both ends of the guide
        translate([x_start, 0, 0]) rotate([90, 0, 90])
            linear_extrude(x_end - x_start)
                round_convex(edge_radius)
                    translate([0, -nose_depth]) square([guide_length, nose_depth + height]);
    }
}

// Arc across the beam: 0 at both beam edges, bow_height at the center. Returns [x, z] points.
function bow(z0) =
    let (w = xi1 - xi0, mid = (xi0 + xi1) / 2,
         R = bow_height > 0 ? (w * w / 4 + bow_height * bow_height) / (2 * bow_height) : 0)
    [for (i = [0 : 40]) let (x = xi0 + w * i / 40, d = x - mid)
        [x, z0 + (bow_height > 0 ? bow_height - (R - sqrt(R * R - d * d)) : 0)]];

// XZ profile of the tunnel: the floor bows up over the beam so the strap glides over a
// curve instead of two edges, the tunnel ceiling follows the floor. Outside the beam the
// tunnel is straight, so the strap can leave the guide and follow the beam side.
module tunnel_profile() {
    f = floor_thickness;
    ch = tunnel_height;
    difference() {
        polygon(concat(
            [[x_start - eps, -1], [x_start - eps, f + ch]],
            bow(f + ch),
            [[x_end + eps, f + ch], [x_end + eps, -1]]
        ));
        // floor, its edges at the beam sides rounded so the strap bends over a round edge
        round_convex(strap_radius)
            polygon(concat([[xi0, -5]], bow(f), [[xi1, -5]]));
    }
}

// Strap tunnel (y = wall .. wall + tunnel_width): a tunnel inside the guide, between
// the floor on the beam and the roof under the sheetrock, with rounded edges at both ends.
module channel() {
    r = strap_radius;
    ch = tunnel_height;
    f = floor_thickness;
    extrude_y(wall, tunnel_width) tunnel_profile();
    // Through the noses, so the strap can leave the guide and follow the beam side.
    // XY profile, from the bottom of the noses up to the ceiling of the tunnel.
    translate([0, 0, -nose_depth - eps]) linear_extrude(nose_depth + eps + f + ch, convexity = 4) {
        // eps overlap on the inner side avoids faces coinciding with the beam pocket
        translate([x_start - eps, wall]) square([nose_thickness + 2 * eps, tunnel_width]);
        translate([x_end - nose_thickness - eps, wall]) square([nose_thickness + 2 * eps, tunnel_width]);
        translate([x_end, wall]) corner_cutter(r);
        translate([x_end, wall + tunnel_width]) mirror([0, 1]) corner_cutter(r);
        translate([x_start, wall]) mirror([1, 0]) corner_cutter(r);
        translate([x_start, wall + tunnel_width]) mirror([1, 1]) corner_cutter(r);
    }
}

// Chamfer cutter in 2D: removes the corner of material lying at u > 0 and v > 0.
module chamfer_2d() {
    polygon([[-eps, -eps], [beam_chamfer + eps, -eps], [-eps, beam_chamfer + eps]]);
}

// XZ section of the beam pocket (the space taken by the beam), reaching below the noses.
module pocket_profile() {
    translate([xi0, -nose_depth - beam_chamfer - 1])
        square([xi1 - xi0, nose_depth + beam_chamfer + 1]);
}

// Chamfers on the edges of the faces that touch the beam: the underside of the floor
// and the inner faces of the noses.
module beam_chamfers() {
    c = beam_chamfer;
    // Both ends of the guide: a frustum around the pocket chamfers the nose edges and the
    // floor edge in one go, so the chamfer runs continuously around the inner corners.
    for (end = [[0, 1], [guide_length, -1]]) translate([0, end[0], 0]) mirror([0, end[1] < 0 ? 1 : 0, 0])
        hull() {
            extrude_y(-eps, eps) offset(delta = c) pocket_profile();
            extrude_y(c, eps) pocket_profile();
        }
    // Edges of the nose ends beside the tunnel (the floor continues there, so nose only)
    translate([0, 0, -nose_depth - eps]) linear_extrude(nose_depth + 2 * eps) {
        translate([xi0, wall + tunnel_width]) rotate(90) chamfer_2d();
        translate([xi0, wall]) rotate(180) chamfer_2d();
        translate([xi1, wall + tunnel_width]) chamfer_2d();
        translate([xi1, wall]) rotate(270) chamfer_2d();
    }
}

module guide() {
    difference() {
        body();
        // render(): one mesh for the cutter, avoids z-fighting of its parts in the preview
        render(convexity = 4) {
            channel();
            beam_chamfers();
        }
    }
}

if (print_orientation) {
    // end face (y = 0) on the bed: the bow and the roundings lie in the layer plane
    translate([0, height, 0]) rotate([90, 0, 0]) guide();
} else {
    guide();
}
