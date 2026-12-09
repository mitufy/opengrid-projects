/*
Licensed Creative Commons Attribution-ShareAlike 4.0 International

Created by mitufy. https://github.com/mitufy

openConnect is a connector system designed for openGrid. https://www.printables.com/model/1559478-openconnect-opengrids-own-connector-system
openGrid is created by David D: https://www.printables.com/model/1214361-opengrid-walldesk-mounting-framework-and-ecosystem.
*/

/* [Main Settings] */
compartment_shape = "Rectangular"; //[Rectangular,Circular,Elliptic]
//The width of each compartment. Use slightly larger values for more wiggle room.
compartment_width = 38;
//The depth of each compartment. Doesn't apply to Circular-shaped compartments, as their depth follows the width.
compartment_depth = 25;
//The height of each compartment. The minimum value for compartment_height+holder_bottom_thickness is around 18.
compartment_height = 26;
//By setting column and row count, you can generate a holder that can hold (column x row) objects.
compartment_column_count = 2;
compartment_row_count = 1;
//This value only applies to Rectangular-shaped compartments.
compartment_corner_rounding = 3;

/* [Holder Body] */
//"Tile Multiple" makes the sides of the holder align with openGrid tiles, but uses more space.
holder_width_mode = "Minimum"; //["Minimum", "Tile Multiple"]
//Setting this value to 0 generates a bottomless holder.
holder_bottom_thickness = 2; //0.1
//The thickness of the outer wall of the holder.
holder_outer_wall_thickness = 2;
//Tilt the container forward for easier access of content. Set to 0 for a standard vertical holder.
holder_tilt_angle = 0; //[0:5:45]
//Increase this value if you want the object to be held farther away from the wall.
holder_back_offset = 0;

/* [Taper Settings] */
//Enable taper to create a compartment shape that narrows as it goes down.
enable_bottom_taper = false;
//Bottom size of each compartment. Values are clamped so they never exceed the top opening.
compartment_bottom_width = 20;
//This value is ignored for circular compartments, as their bottom depth follows bottom width.
compartment_bottom_depth = 10;

/* [Front Opening] */
//Cuts an opening into the front wall.
front_opening_width = 12;
//Set this value equal to compartment_height to cut the front opening down to the bottom.
front_opening_height = 20;
front_opening_rounding = 3; //0.1

/* [openConnect Settings] */
//Adding locking mechanism to more slots makes the fit tighter, but also more difficult to install.
slot_lock_distribution = "Corners"; //["All", "Staggered", "Corners", "Top Corners", "None"]
//Entry ramp direction can matter in tight spaces.
slot_entryramp_flip = false;
//Determine the horizontal position of the slot, when holder width is not a multiple of 28mm.
slot_horizontal_alignment = "Center"; //["Left", "Center", "Right"]
//Determine the vertical position of the slot, when holder height is not a multiple of 28mm.
slot_vertical_alignment = "Top"; //["Top", "Center", "Bottom"]
//Wall-mounted holders use direction "Up", while underdesk holders usually use "Left" or "Right".
slot_slide_direction = "Up"; //[Left,Right,Up,Down]
//Manually offset the horizontal position of the slots. Use this if you want more precise control than offered by slot_horizontal_alignment.
slot_horizontal_offset = 0; //0.1
//Manually offset the vertical position of the slots. Use this if you want more precise control than offered by slot_vertical_alignment.
slot_vertical_offset = 0; //0.1

/* [Front Snaps] */
//Add openConnect snaps to the front wall, opposite the back slots, so another holder can be stacked in front of this one. Not available for tilted holders.
front_snap_enable = false;
//Which slot positions also get a front snap. Positions without room on the front wall (front openings, rounded corners) are skipped.
front_snap_position = "All"; //["All", "Top Row", "Bottom Row", "Corners", "Top Corners", "Edge Rows", "Edge Columns", "Staggered"]
//Cut the bottom end of each snap at 45° (2mm), so the snap prints without support. The snap is then a little weaker: it holds a little less pull-out force. When off, the bottom end of each snap is a 2.6mm flat overhang: add supports under the snaps in your slicer. Applies only to slide direction "Up".
front_snap_bottom_chamfer = true;
//Makes each front snap smaller on all sides by this distance, so a stacked holder goes on more easily. The back slots already have 0.1mm side clearance. Larger values make the stack looser. Print two test coupons to find the value for your printer.
front_snap_clearance = 0.1; //[0:0.05:0.3]
//Show a see-through copy of the holder, stacked on the front snaps. Preview (F5) only.
front_snap_stack_preview = false;
//Generate a small test piece with one slot and one snap instead of the holder. Print two to check the fit.
front_snap_test_coupon = false;

/* [Advanced Settings] */
//Affects the thickness of the divider walls between columns.
holder_vertical_divider_thickness = 2; //0.1
//Affects the thickness of the divider walls between rows.
holder_horizontal_divider_thickness = 2; //0.1
//Increase clearances if the slots feel too tight.
slot_side_clearance = 0.1;
slot_depth_clearance = 0.1;
//Minimum width for bridges. Default is suitable for 0.4mm nozzles, consider increasing when using a larger nozzle.
slot_edge_bridge_min_width = 0.8;
//Minimum width for walls. Default is suitable for 0.4mm nozzles, consider increasing when using a larger nozzle.
slot_edge_wall_min_width = 0.6;

/* [Hidden] */
$fa = 1;
$fs = 0.4;

include <lib/opengrid_base.scad>
use <lib/openconnect_lib.scad>

slot_edge_feature_widen = "Both";
//A slot is generated for every tile by default.
slot_position = "All"; //["All", "Staggered", "Edge Rows", "Edge Columns", "Corners"]
//Double Lock can be very difficult to install. They are intended for small models that only use one or two slots.
slot_lock_side = "Left"; //[Left:Standard, Both:Double]

_slot_cfg = ocslot_cfg(
  edge_feature=slot_edge_feature_widen,
  edge_bridge_min_w=slot_edge_bridge_min_width,
  edge_wall_min_w=slot_edge_wall_min_width,
  side_clearance=slot_side_clearance,
  depth_clearance=slot_depth_clearance
);

slot_wall_min_height = 18;
slot_wall_thickness = 1.2 + struct_val(_slot_cfg, "total_height");

final_compartment_depth = compartment_shape == "Circular" ? compartment_width : compartment_depth;
minimum_holder_width = max(OG_TILE_SIZE, compartment_width * compartment_column_count + holder_vertical_divider_thickness * max(0, compartment_column_count - 1) + holder_outer_wall_thickness * 2);
holder_width = holder_width_mode == "Tile Multiple" ? ceil(minimum_holder_width / OG_TILE_SIZE) * OG_TILE_SIZE : minimum_holder_width;
holder_depth = final_compartment_depth * compartment_row_count + holder_horizontal_divider_thickness * max(0, compartment_row_count - 1) + holder_outer_wall_thickness + slot_wall_thickness;
final_holder_depth = holder_depth + holder_back_offset;
requested_holder_height = max(EPS, compartment_height) + max(0, holder_bottom_thickness);
provisional_holder_height = max(ang_adj_to_hyp(holder_tilt_angle, slot_wall_min_height), requested_holder_height);
//Keep the back wall at least 1mm deep at the base, even if that means reducing the requested tilt.
final_holder_tilt_angle = min(adj_opp_to_ang(provisional_holder_height, final_holder_depth - 1), holder_tilt_angle);
final_holder_height = max(ang_adj_to_hyp(final_holder_tilt_angle, slot_wall_min_height), requested_holder_height);

final_compartment_rounding = min(compartment_corner_rounding, compartment_width / 2, final_compartment_depth / 2);
final_holder_rounding = compartment_shape == "Rectangular" ? max(EPS, min(holder_width / 2, final_holder_depth / 2, final_compartment_rounding + holder_outer_wall_thickness)) : min(holder_width / 2, final_holder_depth / 2, final_compartment_depth / 2 + holder_outer_wall_thickness, compartment_width / 2 + holder_outer_wall_thickness);
holder_shape = rect([holder_width, final_holder_depth], rounding=[final_compartment_rounding, final_compartment_rounding, 0, 0]);

final_compartment_height = max(EPS, final_holder_height - max(0, holder_bottom_thickness));
final_front_opening_height = min(front_opening_height, final_compartment_height);
front_opening_outer_fillet = max(0, min(front_opening_rounding, (compartment_width - front_opening_width) / 2));
front_opening_inner_fillet = max(0, min(front_opening_rounding, front_opening_width / 2));

// compartment_tilt_depth = final_compartment_depth - ang_adj_to_opp(final_holder_tilt_angle, final_compartment_height);
final_compartment_taper_width = enable_bottom_taper ? min(compartment_width, max(1, compartment_bottom_width)) : compartment_width;
final_compartment_taper_depth =
  !enable_bottom_taper ? final_compartment_depth
  : compartment_shape == "Circular" ? final_compartment_taper_width
  : min(final_compartment_depth, max(1, compartment_bottom_depth));
final_depth_taper = adj_opp_to_ang(final_compartment_height, (final_compartment_depth - final_compartment_taper_depth) / 2);
final_width_taper = adj_opp_to_ang(final_compartment_height, (compartment_width - final_compartment_taper_width) / 2);
compartment_sweep_profile =
  compartment_shape == "Rectangular" ? rect([compartment_width, final_compartment_depth], rounding=final_compartment_rounding)
  : compartment_shape == "Circular" ? circle(d=compartment_width) : ellipse(d=[compartment_width, final_compartment_depth]);
compartment_width_scale = final_compartment_taper_width / compartment_width;
compartment_depth_scale = final_compartment_taper_depth / final_compartment_depth;

slot_face_height = ang_hyp_to_adj(final_holder_tilt_angle, final_holder_height);
minimum_slot_side_buffer = 4;
final_slot_h_grids = holder_width_mode == "Tile Multiple" ? max(1, floor(holder_width / OG_TILE_SIZE)) : max(1, floor((holder_width + minimum_slot_side_buffer) / OG_TILE_SIZE));
final_slot_v_grids = max(1, round(slot_face_height / OG_TILE_SIZE));
slot_flat_region = fwd((slot_face_height - round(slot_face_height / OG_TILE_SIZE) * OG_TILE_SIZE) / 2, rect([holder_width, slot_face_height]));
h_offset = slot_horizontal_alignment == "Left" ? -(final_slot_h_grids * OG_TILE_SIZE - holder_width) / 2 : slot_horizontal_alignment == "Right" ? (final_slot_h_grids * OG_TILE_SIZE - holder_width) / 2 : 0;
valign = slot_vertical_alignment == "Top" ? TOP : slot_vertical_alignment == "Bottom" ? BOTTOM : CENTER;

//Front snaps sit opposite the back slots. Seen from the front, the slot grid is mirrored: column i of the snap grid is column (count - 1 - i) of the slot grid, and Left and Right slide directions swap.
front_snap_slide_direction = slot_slide_direction == "Left" ? "Right" : slot_slide_direction == "Right" ? "Left" : slot_slide_direction;
//The same flip as the slots in openconnect_slot_grid.
front_snap_flip = slot_slide_direction == "Right" || slot_slide_direction == "Down" ? !slot_entryramp_flip : slot_entryramp_flip;
//Only with slide direction "Up" does the flat bottom end of a snap face down. With "Down", "Left", and "Right", a load-bearing beveled edge faces down, so it is not cut.
front_snap_bottom_chamfer_size = front_snap_bottom_chamfer && slot_slide_direction == "Up" ? 2 : 0;
front_snap_active = front_snap_enable && !front_snap_test_coupon && final_holder_tilt_angle == 0;
function front_snap_slot_column(i) = final_slot_h_grids - 1 - i;
back_slot_positions =
  !front_snap_active ? []
  : openconnect_grid_positions(
    horizontal_grids=final_slot_h_grids,
    vertical_grids=final_slot_v_grids,
    footprint=zrot(_openconnect_slot_footprint_rotate(slot_slide_direction), struct_val(_slot_cfg, "footprint")),
    position=slot_position,
    limit_region=[slot_flat_region]
  );
//Center of the slot grid on the wall faces, as [x, z] in the prismoid frame.
slot_grid_center = [
  slot_horizontal_offset + h_offset,
  slot_vertical_offset + (valign == TOP ? final_holder_height - final_slot_v_grids * OG_TILE_SIZE / 2 : valign == BOTTOM ? final_slot_v_grids * OG_TILE_SIZE / 2 : final_holder_height / 2),
];
//Flat part of the front wall, without the rounded corners and the front openings.
front_wall_flat_width = holder_width - final_holder_rounding * 2;
front_wall_flat_region = front_snap_active && front_wall_flat_width > 0 ? [rect([front_wall_flat_width, final_holder_height], anchor=FRONT)] : [];
front_opening_region =
  !front_snap_active || front_opening_width <= 0 || front_opening_height <= 0 ? []
  : [
    for (i = [0:compartment_column_count - 1])
      move(
        [(i - (compartment_column_count - 1) / 2) * (compartment_width + holder_vertical_divider_thickness), final_holder_height - final_front_opening_height],
        rect([front_opening_width + front_opening_outer_fillet * 2, final_front_opening_height + 1], anchor=FRONT)
      ),
  ];
front_wall_region = len(front_wall_flat_region) == 0 ? [] : len(front_opening_region) > 0 ? difference(front_wall_flat_region, front_opening_region) : front_wall_flat_region;
front_snap_limit_region = len(front_wall_region) > 0 ? xflip(p=move(-slot_grid_center, p=front_wall_region)) : [];
front_snap_except_pos =
  !front_snap_active ? []
  : [
    for (i = [0:final_slot_h_grids - 1], j = [0:final_slot_v_grids - 1])
      if (!in_list([front_snap_slot_column(i), j], back_slot_positions) || !is_grid_pos_described(front_snap_slot_column(i), j, final_slot_h_grids, final_slot_v_grids, front_snap_position)) [i, j],
  ];
front_snap_positions =
  len(front_snap_limit_region) == 0 ? []
  : openconnect_head_grid_positions(
    horizontal_grids=final_slot_h_grids,
    vertical_grids=final_slot_v_grids,
    head_slide_direction=front_snap_slide_direction,
    except_head_pos=front_snap_except_pos,
    limit_region=front_snap_limit_region
  );
front_snap_locked_count = len([for (p = front_snap_positions) if (is_grid_pos_described(front_snap_slot_column(p[0]), p[1], final_slot_h_grids, final_slot_v_grids, slot_lock_distribution)) p]);

if (front_snap_enable && !front_snap_test_coupon) {
  if (!front_snap_active)
    echo("WARNING: Front snaps are off, because holder_tilt_angle is not 0. A stacked holder would not be parallel to the wall.");
  else if (len(front_snap_positions) == 0)
    echo("WARNING: No front snap fits on the front wall. Make front_opening_width smaller, or make the holder wider.");
  else {
    echo(str("Front snaps: ", len(front_snap_positions), " of ", len(back_slot_positions), " slot positions."));
    if (front_snap_locked_count == 0)
      echo("WARNING: No front snap is opposite a slot with a lock, so a stacked holder with the same settings can lift off. Set slot_lock_distribution to \"All\", or make front_opening_width smaller.");
    if (len(front_snap_positions) == 1 && holder_width > OG_TILE_SIZE * 2)
      echo("WARNING: This wide holder has only one front snap. A stacked holder can rock when its load is not even.");
    if (slot_slide_direction != "Up")
      echo(str("NOTE: With slide direction \"", slot_slide_direction, "\", the outer lip of each front snap starts in mid-air below its neck. Add supports under the snaps in your slicer."));
    else if (!front_snap_bottom_chamfer)
      echo("NOTE: front_snap_bottom_chamfer is off, so the bottom end of each front snap is a 2.6mm flat overhang. Add supports under the snaps in your slicer.");
    if (holder_outer_wall_thickness < 3)
      echo("NOTE: The front snaps pull on the front wall. For stacking, set holder_outer_wall_thickness to 3 or more.");
  }
}

module holder() {
  right(holder_width / 2) zrot(180)
      diff() {
        back((final_compartment_depth * compartment_row_count) / 2 + (holder_horizontal_divider_thickness * max(0, compartment_row_count - 1)) / 2 + slot_wall_thickness + holder_back_offset)
          grid_copies(spacing=[compartment_width + holder_vertical_divider_thickness, final_compartment_depth + holder_horizontal_divider_thickness], n=[compartment_column_count, compartment_row_count])
            up(holder_bottom_thickness) xrot(180)
                tag("remove") linear_sweep(region=compartment_sweep_profile, height=final_compartment_height, scale=[compartment_width_scale, compartment_depth_scale], shift=[0, 0], anchor="original_top");
        prismoid(size1=[holder_width, final_holder_depth], h=final_holder_height, xang=[90, 90], yang=[90 + final_holder_tilt_angle, 90], rounding=[final_holder_rounding, final_holder_rounding, 0, 0], anchor=FRONT + BOTTOM) {
          right(slot_horizontal_offset) up(slot_vertical_offset)
              right(h_offset) attach(FRONT, TOP, align=valign, inside=true)
                  tag("remove") openconnect_slot_grid(slot_cfg=_slot_cfg, slot_type="slot", horizontal_grids=final_slot_h_grids, vertical_grids=final_slot_v_grids, slot_position=slot_position, slot_lock_distribution=slot_lock_distribution, slot_lock_side=slot_lock_side, slot_entryramp_flip=slot_entryramp_flip, slot_slide_direction=slot_slide_direction, excess_thickness=EPS, limit_region=[slot_flat_region]);
          if (len(front_snap_positions) > 0)
            right(slot_horizontal_offset) up(slot_vertical_offset)
                right(h_offset) attach(BACK, BOTTOM, align=valign)
                    tag("keep") openconnect_head_grid(horizontal_grids=final_slot_h_grids, vertical_grids=final_slot_v_grids, head_slide_direction=front_snap_slide_direction, except_head_pos=front_snap_except_pos, head_flip=front_snap_flip, bottom_chamfer=front_snap_bottom_chamfer_size, size_offset=-front_snap_clearance, limit_region=front_snap_limit_region);
          front_opening_depth = holder_outer_wall_thickness + final_compartment_depth / 2 - ang_adj_to_opp(final_depth_taper, final_compartment_height);
          if (front_opening_width > 0 && front_opening_height > 0)
            tag_diff(tag="remove", remove="rm1")
              line_copies(spacing=compartment_width + holder_vertical_divider_thickness, n=compartment_column_count)
                attach(TOP, TOP, align=BACK, inset=-EPS, inside=true)
                  tag("") prismoid(size2=[front_opening_width, front_opening_depth], h=final_front_opening_height, xang=[90, 90], yang=[90 - final_depth_taper, 90]) {
                      if (front_opening_outer_fillet > 0)
                        fwd(ang_adj_to_opp(final_depth_taper, front_opening_outer_fillet) / 2)
                          tag("") edge_mask(holder_bottom_thickness > 0 || final_front_opening_height < final_compartment_height ? [TOP + LEFT, TOP + RIGHT] : [TOP + LEFT, TOP + RIGHT, BOTTOM + LEFT, BOTTOM + RIGHT])
                              rounding_edge_mask(r=front_opening_outer_fillet, spin=90, l=$edge_length + ang_adj_to_opp(final_depth_taper, front_opening_outer_fillet));
                      if (front_opening_inner_fillet > 0 && (holder_bottom_thickness > 0 || final_front_opening_height < final_compartment_height))
                        tag("rm1") edge_mask([BOTTOM + LEFT, BOTTOM + RIGHT])
                            rounding_edge_mask(r=front_opening_inner_fillet);
                    }
        }
      }
}

module front_snap_test_coupon() {
  diff()
    cuboid([OG_TILE_SIZE, slot_wall_thickness, OG_TILE_SIZE], anchor=FRONT + BOTTOM) {
      attach(FRONT, TOP, inside=true)
        tag("remove") openconnect_slot_grid(slot_cfg=_slot_cfg, slot_type="slot", slot_lock_distribution=slot_lock_distribution, slot_lock_side=slot_lock_side, slot_entryramp_flip=slot_entryramp_flip, slot_slide_direction=slot_slide_direction, excess_thickness=EPS);
      attach(BACK, BOTTOM)
        tag("keep") openconnect_head_grid(head_slide_direction=front_snap_slide_direction, head_flip=front_snap_flip, bottom_chamfer=front_snap_bottom_chamfer_size, size_offset=-front_snap_clearance);
    }
}

if (front_snap_test_coupon)
  front_snap_test_coupon();
else {
  holder();
  if (front_snap_stack_preview && len(front_snap_positions) > 0)
    %fwd(final_holder_depth) holder();
}
