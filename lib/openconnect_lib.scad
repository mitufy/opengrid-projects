/*
Licensed Creative Commons Attribution 4.0 International

Created by mitufy. https://github.com/mitufy

openConnect is a connector system designed for openGrid. https://www.printables.com/model/1559478-openconnect-opengrids-own-connector-system
openGrid is created by David D: https://www.printables.com/model/1214361-opengrid-walldesk-mounting-framework-and-ecosystem.
Inspired by David's multiConnect: https://www.printables.com/model/1008622-multiconnect-for-multiboard-v2-modeling-files.
*/
include <opengrid_base.scad>
use <opengrid_threads_lib.scad>

function ochead_cfg(
  bottom_height = OCHEAD_BOTTOM_HEIGHT,
  top_height = OCHEAD_TOP_HEIGHT,
  middle_height = OCHEAD_MIDDLE_HEIGHT,
  large_rect_width = OCHEAD_LARGE_RECT_WIDTH,
  large_rect_height = OCHEAD_LARGE_RECT_HEIGHT,
  large_rect_chamfer = OCHEAD_LARGE_RECT_CHAMFER,
  nub_to_top_distance = OCHEAD_NUB_TO_TOP_DISTANCE,
  nub_depth = OCHEAD_NUB_DEPTH,
  nub_tip_height = OCHEAD_NUB_TIP_HEIGHT,
  nub_fillet = OCHEAD_NUB_FILLET,
  back_pos_offset = OCHEAD_BACK_POS_OFFSET
) =
  let (
    small_rect_width = large_rect_width - middle_height * 2,
    small_rect_height = large_rect_height - middle_height,
    small_rect_chamfer = large_rect_chamfer - middle_height + ang_adj_to_opp(45 / 2, middle_height),
    total_height = top_height + middle_height + bottom_height,
    middle_to_bottom = large_rect_height - large_rect_width / 2 - back_pos_offset,
    bottom_profile = back(large_rect_width / 2 + back_pos_offset, rect([large_rect_width, large_rect_height], chamfer=[large_rect_chamfer, large_rect_chamfer, 0, 0], anchor=BACK)),
    top_profile = back(small_rect_width / 2 + back_pos_offset, rect([small_rect_width, small_rect_height], chamfer=[small_rect_chamfer, small_rect_chamfer, 0, 0], anchor=BACK))
  ) struct_set(
    [], [
      "bottom_height",
      bottom_height,
      "top_height",
      top_height,
      "middle_height",
      middle_height,
      "large_rect_width",
      large_rect_width,
      "large_rect_height",
      large_rect_height,
      "large_rect_chamfer",
      large_rect_chamfer,
      "nub_to_top_distance",
      nub_to_top_distance,
      "nub_depth",
      nub_depth,
      "nub_tip_height",
      nub_tip_height,
      "nub_fillet",
      nub_fillet,
      "back_pos_offset",
      back_pos_offset,
      "small_rect_width",
      small_rect_width,
      "small_rect_height",
      small_rect_height,
      "small_rect_chamfer",
      small_rect_chamfer,
      "total_height",
      total_height,
      "middle_to_bottom",
      middle_to_bottom,
      "bottom_profile",
      bottom_profile,
      "top_profile",
      top_profile,
    ]
  );

function ocslot_cfg(
  edge_feature = "Both",
  edge_bridge_min_w = 0.8,
  edge_wall_min_w = 0.6,
  side_clearance = 0.10,
  depth_clearance = 0.10,
  footprint_wall = 2,
  vase_linewidth = 0.6,
  vase_overhang_angle = 45,
  head_cfg = ochead_cfg()
) =
  let (
    _head_cfg = struct_merge(ochead_cfg(), head_cfg),
    head_middle_height = struct_val(_head_cfg, "middle_height"),
    head_nub_to_top = struct_val(_head_cfg, "nub_to_top_distance"),
    head_large_rect_width = struct_val(_head_cfg, "large_rect_width"),
    head_large_rect_height = struct_val(_head_cfg, "large_rect_height"),
    head_large_rect_chamfer = struct_val(_head_cfg, "large_rect_chamfer"),
    head_small_rect_width = struct_val(_head_cfg, "small_rect_width"),
    head_small_rect_height = struct_val(_head_cfg, "small_rect_height"),
    head_small_rect_chamfer = struct_val(_head_cfg, "small_rect_chamfer"),
    head_back_pos_offset = struct_val(_head_cfg, "back_pos_offset"),
    bottom_height = struct_val(_head_cfg, "bottom_height") + ang_adj_to_opp(45 / 2, side_clearance) + depth_clearance,
    top_height = struct_val(_head_cfg, "top_height") - ang_adj_to_opp(45 / 2, side_clearance),
    total_height = top_height + head_middle_height + bottom_height,
    nub_to_top_distance = head_nub_to_top + side_clearance,
    small_rect_width = head_small_rect_width + side_clearance * 2,
    small_rect_height = head_small_rect_height + side_clearance * 2,
    small_rect_chamfer = head_small_rect_chamfer + side_clearance - ang_adj_to_opp(45 / 2, side_clearance),
    large_rect_width = head_large_rect_width + side_clearance * 2,
    large_rect_height = head_large_rect_height + side_clearance * 2,
    large_rect_chamfer = head_large_rect_chamfer + side_clearance - ang_adj_to_opp(45 / 2, side_clearance),
    middle_to_bottom = large_rect_height - large_rect_width / 2 - head_back_pos_offset,
    top_profile = back(
      small_rect_width / 2 + head_back_pos_offset,
      rect([small_rect_width, small_rect_height], chamfer=[small_rect_chamfer, small_rect_chamfer, 0, 0], anchor=BACK)
    ),
    bottom_profile = back(
      large_rect_width / 2 + head_back_pos_offset,
      rect([large_rect_width, large_rect_height], chamfer=[large_rect_chamfer, large_rect_chamfer, 0, 0], anchor=BACK)
    ),
    footprint = back(
      large_rect_width / 2 + head_back_pos_offset + footprint_wall,
      rect(
        [
          large_rect_width + footprint_wall * 2,
          large_rect_height + footprint_wall * 2,
        ],
        chamfer=[
          large_rect_chamfer + footprint_wall - ang_adj_to_opp(45 / 2, footprint_wall),
          large_rect_chamfer + footprint_wall - ang_adj_to_opp(45 / 2, footprint_wall),
          0,
          0,
        ],
        anchor=BACK
      )
    ),
    top_bridge_offset = (edge_feature == "Both" || edge_feature == "Top") ? max(0, edge_bridge_min_w - top_height) : 0,
    side_bridge_offset = (edge_feature == "Both" || edge_feature == "Side") ? max(0, edge_bridge_min_w - top_height) : 0,
    side_cliff_offset = (edge_feature == "Both" || edge_feature == "Side") ? max(0, edge_wall_min_w - top_height) : 0,
    bridge_offset_profile = right(side_bridge_offset / 2 - side_cliff_offset / 2, back(small_rect_width / 2 + head_back_pos_offset + top_bridge_offset, rect([small_rect_width + side_bridge_offset + side_cliff_offset, small_rect_height + OCSLOT_MOVE_DISTANCE + OCSLOT_ONRAMP_CLEARANCE + top_bridge_offset], chamfer=[small_rect_chamfer + top_bridge_offset + side_bridge_offset, small_rect_chamfer + top_bridge_offset + side_cliff_offset, 0, 0], anchor=BACK))),
    vase_wall_thickness = vase_linewidth * 2,
    vase_bottom_height = bottom_height + ang_adj_to_opp(45 / 2, vase_wall_thickness),
    vase_top_height = top_height - ang_adj_to_opp(45 / 2, vase_wall_thickness),
    vase_sweep_profile_base = [
      [0, 0],
      [0, vase_bottom_height],
      [min(head_middle_height, total_height - vase_bottom_height), total_height],
      [head_middle_height + vase_wall_thickness, total_height],
      [head_middle_height + vase_wall_thickness, bottom_height + head_middle_height],
      [vase_wall_thickness, bottom_height],
      [vase_wall_thickness, 0],
    ],
    vase_sweep_profile = total_height - vase_bottom_height > head_middle_height ? list_insert(vase_sweep_profile_base, 2, [head_middle_height, vase_bottom_height + head_middle_height]) : vase_sweep_profile_base
  ) struct_set(
    [], [
      "edge_feature",
      edge_feature,
      "edge_bridge_min_w",
      edge_bridge_min_w,
      "edge_wall_min_w",
      edge_wall_min_w,
      "side_clearance",
      side_clearance,
      "depth_clearance",
      depth_clearance,
      "footprint_wall",
      footprint_wall,
      "bottom_height",
      bottom_height,
      "top_height",
      top_height,
      "total_height",
      total_height,
      "nub_to_top_distance",
      nub_to_top_distance,
      "small_rect_width",
      small_rect_width,
      "small_rect_height",
      small_rect_height,
      "small_rect_chamfer",
      small_rect_chamfer,
      "large_rect_width",
      large_rect_width,
      "large_rect_height",
      large_rect_height,
      "large_rect_chamfer",
      large_rect_chamfer,
      "middle_to_bottom",
      middle_to_bottom,
      "top_profile",
      top_profile,
      "bottom_profile",
      bottom_profile,
      "footprint",
      footprint,
      "top_bridge_offset",
      top_bridge_offset,
      "side_bridge_offset",
      side_bridge_offset,
      "side_cliff_offset",
      side_cliff_offset,
      "bridge_offset_profile",
      bridge_offset_profile,
      "vase_linewidth",
      vase_linewidth,
      "vase_wall_thickness",
      vase_wall_thickness,
      "vase_bottom_height",
      vase_bottom_height,
      "vase_top_height",
      vase_top_height,
      "vase_sweep_profile",
      vase_sweep_profile,
      "vase_overhang_angle",
      vase_overhang_angle,
      "head_cfg",
      _head_cfg,
    ]
  );

function connector_slot_cfg(
  coin_slot_height = 2.6,
  coin_slot_width = 13,
  coin_slot_thickness = 2.4,
  flat_slot_height = 5,
  flat_slot_width = 6.5,
  flat_slot_height_offset = 0.7,
  flat_slot_start_thickness = 1.8,
  flat_slot_end_thickness = 1.2
) =
  let (
    coin_slot_radius = coin_slot_height / 2 + coin_slot_width ^ 2 / (8 * coin_slot_height)
  ) struct_set(
    [], [
      "coin_slot_height",
      coin_slot_height,
      "coin_slot_width",
      coin_slot_width,
      "coin_slot_thickness",
      coin_slot_thickness,
      "coin_slot_radius",
      coin_slot_radius,
      "flat_slot_height",
      flat_slot_height,
      "flat_slot_width",
      flat_slot_width,
      "flat_slot_height_offset",
      flat_slot_height_offset,
      "flat_slot_start_thickness",
      flat_slot_start_thickness,
      "flat_slot_end_thickness",
      flat_slot_end_thickness,
    ]
  );

module openconnect_head(head_type = "head", head_cfg = [], slot_cfg = [], add_nubs = "Both", nub_flattop = false, nub_taperin = true, excess_thickness = 0, size_offset = 0, anchor = BOTTOM, spin = 0, orient = UP) {
  _head_cfg = struct_merge(ochead_cfg(), head_cfg);
  cfg = head_type == "head" ? _head_cfg : struct_merge(ocslot_cfg(head_cfg=_head_cfg), slot_cfg);

  _nub_depth = struct_val(_head_cfg, "nub_depth");
  _nub_tip_height = struct_val(_head_cfg, "nub_tip_height");
  _nub_fillet = struct_val(_head_cfg, "nub_fillet");
  _middle_height = struct_val(_head_cfg, "middle_height");
  _back_pos_offset = struct_val(_head_cfg, "back_pos_offset");

  bottom_profile = struct_val(cfg, "bottom_profile");
  top_profile = struct_val(cfg, "top_profile");
  bottom_height = struct_val(cfg, "bottom_height");
  top_height = struct_val(cfg, "top_height");
  large_rect_width = struct_val(cfg, "large_rect_width");
  large_rect_height = struct_val(cfg, "large_rect_height");
  nub_to_top_distance = struct_val(cfg, "nub_to_top_distance");

  total_height = bottom_height + top_height + _middle_height;

  // Slot heads may inset the right nub when the top bridge widens. ochead_cfg does not have this parameter.
  nub_inset_right = struct_val(cfg, "side_bridge_offset", 0);

  nub_angle_left = nub_taperin ? adj_opp_to_ang(_middle_height, _middle_height - _nub_depth) : 0;
  // bridging doesn't work well with tapered nub
  // nub_angle_right =
  //   nub_taperin && _middle_height - _nub_depth - nub_inset_right > 0 ? adj_opp_to_ang(_middle_height - nub_inset_right, _middle_height - _nub_depth - nub_inset_right)
  //   : 0;

  attachable(anchor, spin, orient, size=[large_rect_width, large_rect_width, total_height]) {
    tag_scope() down(total_height / 2) difference() {
          union() {
            linear_extrude(h=bottom_height) polygon(offset(bottom_profile, delta=size_offset));
            up(bottom_height - EPS) hull() {
                up(_middle_height) linear_extrude(h=EPS) polygon(offset(top_profile, delta=size_offset));
                linear_extrude(h=EPS) polygon(offset(bottom_profile, delta=size_offset));
              }
            if (top_height + excess_thickness > 0)
              up(bottom_height + _middle_height - EPS)
                linear_extrude(h=top_height + excess_thickness + EPS) polygon(offset(top_profile, delta=size_offset));
          }
          back(large_rect_width / 2 - nub_to_top_distance + _back_pos_offset) {
            if (add_nubs == "Left" || add_nubs == "Both")
              left(large_rect_width / 2 + size_offset + EPS)
                openconnect_lock(bottom_height=bottom_height, middle_height=_middle_height, nub_depth=_nub_depth, nub_tip_height=_nub_tip_height, nub_fillet=_nub_fillet, nub_angle=nub_angle_left, nub_flattop=nub_flattop);
            if (add_nubs == "Right" || add_nubs == "Both")
              right(large_rect_width / 2 + size_offset + EPS)
                xflip() openconnect_lock(bottom_height=bottom_height, middle_height=_middle_height, nub_depth=_nub_depth, nub_tip_height=_nub_tip_height, nub_fillet=_nub_fillet, nub_angle=0, nub_flattop=nub_flattop);
          }
        }
    children();
  }
}
module openconnect_lock(bottom_height, middle_height, nub_depth = OCHEAD_NUB_DEPTH, nub_tip_height = OCHEAD_NUB_TIP_HEIGHT, nub_fillet = OCHEAD_NUB_FILLET, nub_angle = 0, nub_flattop = false) {
  right(nub_depth) zrot(-90) {
      linear_extrude(bottom_height)
        trapezoid(h=nub_depth, w2=nub_tip_height, ang=[nub_flattop ? 90 : 45, 45], rounding=[nub_fillet, nub_flattop ? 0 : nub_fillet, nub_flattop ? 0 : -nub_fillet, -nub_fillet], anchor=BACK, $fn=64);
      up(bottom_height)
        linear_extrude(v=[0, tan(nub_angle) * middle_height, middle_height])
          trapezoid(h=nub_depth, w2=nub_tip_height, ang=[nub_flattop ? 90 : 45, 45], rounding=[nub_fillet, nub_flattop ? 0 : nub_fillet, nub_flattop ? 0 : -nub_fillet, -nub_fillet], anchor=BACK, $fn=64);
    }
}
module openconnect_slot(slot_type = "slot", slot_cfg = [], add_nubs = "Left", slot_entryramp_flip = false, excess_thickness = EPS, excess_length = 0, anchor = BOTTOM, spin = 0, orient = UP) {
  cfg = struct_merge(ocslot_cfg(), slot_cfg);

  ocslot_edge_wall_min_width = struct_val(cfg, "edge_wall_min_w");

  ocslot_bottom_height = struct_val(cfg, "bottom_height");
  ocslot_top_height = struct_val(cfg, "top_height");
  ocslot_total_height = struct_val(cfg, "total_height");
  ocslot_nub_to_top_distance = struct_val(cfg, "nub_to_top_distance");
  ocslot_small_rect_width = struct_val(cfg, "small_rect_width");
  ocslot_small_rect_height = struct_val(cfg, "small_rect_height");
  ocslot_small_rect_chamfer = struct_val(cfg, "small_rect_chamfer");
  ocslot_large_rect_width = struct_val(cfg, "large_rect_width");
  ocslot_large_rect_height = struct_val(cfg, "large_rect_height");
  ocslot_large_rect_chamfer = struct_val(cfg, "large_rect_chamfer");
  ocslot_middle_to_bottom = struct_val(cfg, "middle_to_bottom");

  ocslot_top_profile = struct_val(cfg, "top_profile");
  ocslot_bottom_profile = struct_val(cfg, "bottom_profile");
  ocslot_footprint_wall = struct_val(cfg, "footprint_wall");
  ocslot_footprint = struct_val(cfg, "footprint");

  attachable(anchor, spin, orient, size=[OG_TILE_SIZE, OG_TILE_SIZE, ocslot_total_height]) {
    tag_scope() down(ocslot_total_height / 2) if (slot_type == "slot")
        conditional_flip(axis="X", condition=slot_entryramp_flip) ocslot_body(excess_thickness=excess_thickness, excess_length=excess_length);
      else if (slot_type == "vase")
        ocvase_body();
    children();
  }
  module ocvase_body(cfg = cfg) {
    ocvase_wall_thickness = struct_val(cfg, "vase_wall_thickness");
    ocvase_bottom_height = struct_val(cfg, "vase_bottom_height");
    ocvase_top_height = struct_val(cfg, "vase_top_height");
    ocvase_sweep_profile = struct_val(cfg, "vase_sweep_profile");
    ocvase_overhang_angle = struct_val(cfg, "vase_overhang_angle");
    straight_base_length = ocslot_large_rect_height - ocslot_large_rect_chamfer;
    straight_extra_length = tan(ocvase_overhang_angle) * ocslot_total_height;
    _slot_head_cfg = struct_val(cfg, "head_cfg", ochead_cfg());
    _middle_height = struct_val(_slot_head_cfg, "middle_height");
    nub_angle = adj_opp_to_ang(_middle_height, _middle_height - struct_val(_slot_head_cfg, "nub_depth"));
    sweep_corner_radius = ocvase_wall_thickness * sqrt(2);
    sweep_corner_offset = ang_adj_to_opp(45 / 2, sweep_corner_radius - ocvase_wall_thickness);
    vase_sweep_path = ["setdir", 90, "move", straight_extra_length + straight_base_length - sweep_corner_offset, "arcleft", sweep_corner_radius, 45, "move", ocslot_large_rect_chamfer * sqrt(2)];
    fwd(ocslot_middle_to_bottom + straight_extra_length)
      diff() {
        xflip_copy() right(ocvase_wall_thickness + ocslot_large_rect_width / 2) path_sweep(ocvase_sweep_profile, path=turtle(vase_sweep_path));
        if (add_nubs == "Left" || add_nubs == "Right" || add_nubs == "Both")
          conditional_flip(axis="X", copy=add_nubs == "Both", condition=add_nubs == "Right" || add_nubs == "Both")
            left(ocvase_wall_thickness + ocslot_large_rect_width / 2) back(ocslot_large_rect_height + straight_extra_length - ocslot_nub_to_top_distance) {
                _nub_depth = struct_val(_slot_head_cfg, "nub_depth");
                _nub_tip_h = struct_val(_slot_head_cfg, "nub_tip_height");
                _nub_fillet = struct_val(_slot_head_cfg, "nub_fillet");
                right(ocvase_wall_thickness)
                  openconnect_lock(bottom_height=ocslot_bottom_height, middle_height=_middle_height, nub_depth=_nub_depth, nub_tip_height=_nub_tip_h, nub_fillet=_nub_fillet, nub_angle=nub_angle);
                left(EPS)
                  tag("remove") openconnect_lock(bottom_height=ocvase_bottom_height, middle_height=_middle_height, nub_depth=_nub_depth, nub_tip_height=_nub_tip_h, nub_fillet=_nub_fillet, nub_angle=nub_angle);
              }
        xrot(90 - ocvase_overhang_angle) tag("remove") cuboid([OG_TILE_SIZE, 60, ocslot_total_height * 2], anchor=BOTTOM + FRONT);
      }
  }
  module ocslot_body(excess_thickness = 0, excess_length = 0) {
    _slot_head_cfg = struct_val(cfg, "head_cfg", ochead_cfg());
    _middle_height = struct_val(_slot_head_cfg, "middle_height");
    _back_pos_offset = struct_val(_slot_head_cfg, "back_pos_offset");
    _slot_move_distance = struct_val(_slot_head_cfg, "slot_move_distance", OCSLOT_MOVE_DISTANCE);
    _slot_onramp_clearance = struct_val(_slot_head_cfg, "slot_onramp_clearance", OCSLOT_ONRAMP_CLEARANCE);

    ocslot_bridge_offset_profile = struct_val(cfg, "bridge_offset_profile");
    ocslot_side_excess_profile = [
      [0, 0],
      [ocslot_large_rect_width / 2, 0],
      [ocslot_large_rect_width / 2, ocslot_bottom_height],
      [ocslot_small_rect_width / 2, ocslot_bottom_height + _middle_height],
      [ocslot_small_rect_width / 2, ocslot_bottom_height + _middle_height + ocslot_top_height + excess_thickness],
      [0, ocslot_bottom_height + _middle_height + ocslot_top_height + excess_thickness],
    ];
    difference() {
      union() {
        openconnect_head(head_type="slot", slot_cfg=cfg, add_nubs=add_nubs, excess_thickness=excess_thickness);
        back(_back_pos_offset) xrot(90) up(ocslot_middle_to_bottom) linear_extrude(_slot_move_distance + _slot_onramp_clearance + _back_pos_offset + excess_length) xflip_copy() polygon(ocslot_side_excess_profile);
        up(ocslot_bottom_height) linear_extrude(ocslot_top_height + _middle_height + EPS) polygon(ocslot_bridge_offset_profile);
        fwd(_slot_move_distance) {
          linear_extrude(ocslot_bottom_height + EPS) onramp_2d(excess_length=excess_length);
          up(ocslot_bottom_height)
            linear_extrude(_middle_height * sqrt(2) + EPS, v=[-1, 0, 1]) onramp_2d(excess_length=excess_length);
          left(_middle_height) up(ocslot_bottom_height + _middle_height)
              linear_extrude(ocslot_top_height + excess_thickness) onramp_2d(excess_length=excess_length);
        }
        if (excess_thickness > 0)
          fwd(ocslot_small_rect_chamfer) cuboid([ocslot_small_rect_width, ocslot_small_rect_height, ocslot_total_height + excess_thickness], anchor=BOTTOM);
      }
      if (ocslot_edge_wall_min_width - excess_length > 0)
        fwd(OG_TILE_SIZE / 2)
          cuboid([OG_TILE_SIZE, ocslot_edge_wall_min_width, ocslot_bottom_height + _middle_height + ocslot_top_height + excess_thickness + EPS], anchor=FRONT + BOTTOM);
    }
  }
  module onramp_2d(excess_length = 0) {
    _slot_head_cfg = struct_val(cfg, "head_cfg", ochead_cfg());
    _middle_height = struct_val(_slot_head_cfg, "middle_height");
    _back_pos_offset = struct_val(_slot_head_cfg, "back_pos_offset");
    _slot_onramp_clearance = struct_val(_slot_head_cfg, "slot_onramp_clearance", OCSLOT_ONRAMP_CLEARANCE);
    offset(delta=_slot_onramp_clearance)
      left(_slot_onramp_clearance + _middle_height) back(ocslot_large_rect_width / 2 + _back_pos_offset) {
          rect([ocslot_large_rect_width, ocslot_large_rect_height + excess_length], chamfer=[ocslot_large_rect_chamfer, ocslot_large_rect_chamfer, 0, 0], anchor=TOP);
          trapezoid(h=4, w1=ocslot_large_rect_width - ocslot_large_rect_chamfer * 2, ang=[45, 45], anchor=BOTTOM);
        }
  }
}

function _openconnect_slot_footprint_rotate(slot_slide_direction) =
  slot_slide_direction == "Left" ? 90
  : slot_slide_direction == "Right" ? -90
  : slot_slide_direction == "Down" ? 180
  : 0;

module openconnect_slot_grid_limit_debug(slot_cfg = [], horizontal_grids = 1, vertical_grids = 1, slot_slide_direction = "Up", excess_thickness = EPS, excess_length = 0, limit_region = [], anchor = BOTTOM, spin = 0, orient = UP) {
  cfg = struct_merge(ocslot_cfg(), slot_cfg);
  ocslot_total_height = struct_val(cfg, "total_height");
  ocslot_footprint = struct_val(cfg, "footprint");
  has_limit_region = is_region(limit_region);
  footprint_rotate = _openconnect_slot_footprint_rotate(slot_slide_direction);
  debug_z = ocslot_total_height / 2 + excess_thickness + EPS;
  debug_h = 0.04;
  attachable(anchor, spin, orient, size=[horizontal_grids * OG_TILE_SIZE, vertical_grids * OG_TILE_SIZE, ocslot_total_height]) {
    tag_scope() {
      if (has_limit_region)
        %color("blue", 0.18)
          up(debug_z)
            linear_extrude(height=debug_h)
              region(limit_region);
      for (i = [0:horizontal_grids - 1])
        for (j = [0:vertical_grids - 1]) {
          x_offset = -(horizontal_grids - i * 2 - 1) * OG_TILE_SIZE / 2;
          y_offset = (vertical_grids - j * 2 - 1) * OG_TILE_SIZE / 2;
          checked_footprint = zrot(footprint_rotate, ocslot_footprint);
          footprint_in_region = !has_limit_region || is_pos_shape_in_region(cp=[x_offset, y_offset], footprint=checked_footprint, limit_region=limit_region);
          footprint_path = [for (pt = checked_footprint) [x_offset, y_offset] + pt];
          %color(has_limit_region ? (footprint_in_region ? "green" : "red") : "orange", 0.28)
            up(debug_z + debug_h)
              linear_extrude(height=debug_h)
                polygon(footprint_path);
        }
    }
    children();
  }
}

module openconnect_slot_grid(slot_cfg = [], slot_type = "slot", horizontal_grids = 1, vertical_grids = 1, slot_slide_direction = "Up", slot_position = "All", slot_lock_distribution = "None", slot_lock_side = "Left", slot_entryramp_flip = false, excess_thickness = EPS, excess_length = 0, except_slot_pos = [], chamfer = 0, rounding = 0, limit_region = [], anchor = BOTTOM, spin = 0, orient = UP) {
  cfg = struct_merge(ocslot_cfg(), slot_cfg);
  // Slot dimensions needed for grid sizing/placement
  ocslot_total_height = struct_val(cfg, "total_height");
  ocslot_footprint = struct_val(cfg, "footprint");
  has_limit_region = is_region(limit_region);
  attachable(anchor, spin, orient, size=[horizontal_grids * OG_TILE_SIZE, vertical_grids * OG_TILE_SIZE, ocslot_total_height]) {
    grid_slot_spin = slot_slide_direction == "Left" ? -90 : slot_slide_direction == "Right" ? 90 : slot_slide_direction == "Down" ? 180 : 0;
    grid_slot_flip = slot_slide_direction == "Right" || slot_slide_direction == "Down" ? !slot_entryramp_flip : slot_entryramp_flip;
    footprint_rotate = _openconnect_slot_footprint_rotate(slot_slide_direction);
    down(ocslot_total_height / 2) tag_scope()
        intersect() {
          cuboid([horizontal_grids * OG_TILE_SIZE, vertical_grids * OG_TILE_SIZE, ocslot_total_height + excess_thickness], edges="Z", chamfer=chamfer, rounding=rounding, anchor=BOTTOM) {
            if (excess_length > 0)
              attach(FRONT, BACK)
                cuboid([horizontal_grids * OG_TILE_SIZE, excess_length, ocslot_total_height + excess_thickness], anchor=BOTTOM);
            for (i = [0:horizontal_grids - 1])
              for (j = [0:vertical_grids - 1]) {
                x_offset = -(horizontal_grids - i * 2 - 1) * OG_TILE_SIZE / 2;
                y_offset = (vertical_grids - j * 2 - 1) * OG_TILE_SIZE / 2;
                checked_footprint = zrot(footprint_rotate, ocslot_footprint);
                if (!has_limit_region || is_pos_shape_in_region(cp=[x_offset, y_offset], footprint=checked_footprint, limit_region=limit_region))
                  if (is_grid_pos_described(i, j, horizontal_grids, vertical_grids, slot_position, except_slot_pos))
                    right(x_offset) back(y_offset)
                        attach(BOTTOM, BOTTOM, inside=true, spin=grid_slot_spin)
                          tag("intersect") openconnect_slot(slot_type=slot_type, slot_cfg=slot_cfg, add_nubs=is_grid_pos_described(i, j, horizontal_grids, vertical_grids, slot_lock_distribution) ? slot_lock_side : "", slot_entryramp_flip=grid_slot_flip, excess_thickness=excess_thickness, excess_length=excess_length);
              }
          }
        }
    children();
  }
}
//END openConnect slot modules

//BEGIN openConnect head modules
// Returns the [i, j] grid positions that match position and whose footprint lies fully within limit_region.
function openconnect_grid_positions(horizontal_grids = 1, vertical_grids = 1, footprint = [], position = "All", except_pos = [], limit_region = []) =
  [
    for (i = [0:horizontal_grids - 1], j = [0:vertical_grids - 1])
      let (
        x_offset = -(horizontal_grids - i * 2 - 1) * OG_TILE_SIZE / 2,
        y_offset = (vertical_grids - j * 2 - 1) * OG_TILE_SIZE / 2
      ) if (
        (!is_region(limit_region) || is_pos_shape_in_region(cp=[x_offset, y_offset], footprint=footprint, limit_region=limit_region))
        && is_grid_pos_described(i, j, horizontal_grids, vertical_grids, position, except_pos)
      ) [i, j],
  ];
// The area where a head touches its mounting surface. The wider outer part of the head does not touch it.
function openconnect_head_footprint(head_cfg = [], margin = 0) =
  offset(struct_val(struct_merge(ochead_cfg(), head_cfg), "top_profile"), delta=margin, closed=true);
function openconnect_head_grid_positions(head_cfg = [], horizontal_grids = 1, vertical_grids = 1, head_slide_direction = "Up", head_position = "All", except_head_pos = [], footprint_margin = 0.5, limit_region = []) =
  openconnect_grid_positions(
    horizontal_grids=horizontal_grids,
    vertical_grids=vertical_grids,
    footprint=zrot(_openconnect_slot_footprint_rotate(head_slide_direction), openconnect_head_footprint(head_cfg, footprint_margin)),
    position=head_position,
    except_pos=except_head_pos,
    limit_region=limit_region
  );
// A grid of openConnect heads, the counterpart of openconnect_slot_grid. Heads stand on the BOTTOM face and point toward TOP.
// head_slide_direction is the direction the chamfered end of each head points, seen from the TOP side.
// Set head_flip to the flip state of the mating slots (see grid_slot_flip in openconnect_slot_grid), so the tapered lock recess of each head meets the tapered lock nub of its slot.
// bottom_chamfer cuts the end opposite the chamfered end at 45°, starting at the outer face. The lock recesses and the load-bearing chamfered end stay the same.
// size_offset grows (positive) or shrinks (negative) each head on all sides, as in openconnect_head. The lock recesses move with the sides.
module openconnect_head_grid(head_cfg = [], horizontal_grids = 1, vertical_grids = 1, head_slide_direction = "Up", head_position = "All", except_head_pos = [], head_flip = false, bottom_chamfer = 0, size_offset = 0, excess_thickness = EPS, footprint_margin = 0.5, limit_region = [], anchor = BOTTOM, spin = 0, orient = UP) {
  _head_cfg = struct_merge(ochead_cfg(), head_cfg);
  ochead_total_height = struct_val(_head_cfg, "total_height");
  ochead_bottom_y = struct_val(_head_cfg, "large_rect_width") / 2 + struct_val(_head_cfg, "back_pos_offset") - struct_val(_head_cfg, "large_rect_height") - size_offset;
  _bottom_chamfer = min(max(0, bottom_chamfer), ochead_total_height);
  head_rotate = _openconnect_slot_footprint_rotate(head_slide_direction);
  positions = openconnect_head_grid_positions(
    head_cfg=_head_cfg, horizontal_grids=horizontal_grids, vertical_grids=vertical_grids, head_slide_direction=head_slide_direction,
    head_position=head_position, except_head_pos=except_head_pos, footprint_margin=footprint_margin, limit_region=limit_region
  );
  attachable(anchor, spin, orient, size=[horizontal_grids * OG_TILE_SIZE, vertical_grids * OG_TILE_SIZE, ochead_total_height]) {
    down(ochead_total_height / 2) tag_scope()
        for (pos = positions) {
          x_offset = -(horizontal_grids - pos[0] * 2 - 1) * OG_TILE_SIZE / 2;
          y_offset = (vertical_grids - pos[1] * 2 - 1) * OG_TILE_SIZE / 2;
          // yrot keeps the chamfered end pointing to +Y while the head TOP turns to face the mounting surface.
          right(x_offset) back(y_offset) zrot(head_rotate) yrot(180)
                conditional_flip(axis="X", condition=head_flip)
                  // With anchor=TOP the outer face of the head is at z = -ochead_total_height.
                  conditional_half(v=[0, 1, 1], pos_offset=[0, ochead_bottom_y + _bottom_chamfer, -ochead_total_height], condition=_bottom_chamfer > 0)
                    openconnect_head(head_type="head", head_cfg=_head_cfg, add_nubs="Both", excess_thickness=excess_thickness, size_offset=size_offset, anchor=TOP);
        }
    children();
  }
}
//END openConnect head modules

//BEGIN openConnect connectors
module openconnect_screw(threads_height = OG_STANDARD_THICKNESS, text_cfg = [], head_cfg = [], connectorslot_cfg = [], threads_cfg = [], folded = false) {
  _head_cfg = struct_merge(ochead_cfg(), head_cfg);
  _total_height = struct_val(_head_cfg, "total_height");
  _middle_to_bot = struct_val(_head_cfg, "middle_to_bottom");
  _slot_cfg = struct_merge(connector_slot_cfg(), connectorslot_cfg);

  ocfold_gap_width = FOLD_GAP_WIDTH;
  ocfold_gap_height = FOLD_GAP_HEIGHT;
  ocscrew_overhang_cyl_diameter = 15.6;

  ocscrew_coin_slot_height = struct_val(_slot_cfg, "coin_slot_height");
  ocscrew_coin_slot_width = struct_val(_slot_cfg, "coin_slot_width");
  ocscrew_coin_slot_thickness = struct_val(_slot_cfg, "coin_slot_thickness");
  ocscrew_coin_slot_radius = struct_val(_slot_cfg, "coin_slot_radius");
  ocscrew_flat_slot_height = struct_val(_slot_cfg, "flat_slot_height");
  ocscrew_flat_slot_width = struct_val(_slot_cfg, "flat_slot_width");
  ocscrew_flat_slot_height_offset = struct_val(_slot_cfg, "flat_slot_height_offset");
  ocscrew_flat_slot_start_thickness = struct_val(_slot_cfg, "flat_slot_start_thickness");
  ocscrew_flat_slot_end_thickness = struct_val(_slot_cfg, "flat_slot_end_thickness");

  _shifted_offsets = [for (p = struct_val(text_cfg, "pos_offsets", [])) [p[0], p[1] + (folded ? 2 : 0)]];
  _text_cfg_shifted = struct_set(text_cfg, ["pos_offsets", _shifted_offsets]);

  tag_scope() conditional_fold(
      body_thickness=threads_height + _total_height,
      fold_position=_middle_to_bot + EPS,
      fold_gap_width=ocfold_gap_width, fold_gap_height=ocfold_gap_height,
      fold_sliceoff=ocfold_gap_width / 2, condition=folded
    )
      up(threads_height + _total_height) xrot(180) zrot(180)
            diff() {
              up(_total_height - EPS)
                positive_snap_threads(threads_height=threads_height, threads_cfg=threads_cfg, text_cfg=_text_cfg_shifted);
              tag_intersect("") {
                tag(folded ? "keep" : "") openconnect_head(head_type="head", add_nubs="Both", head_cfg=_head_cfg);
                if (!folded)
                  tag("intersect") up(_total_height - EPS) right(0.32) back(0.45)
                          cyl(d2=ocscrew_overhang_cyl_diameter, d1=ocscrew_overhang_cyl_diameter + _total_height * 2, h=_total_height, anchor=TOP);
              }
              tag("remove") up(ocscrew_coin_slot_height) zrot(90) xrot(90)
                      cyl(r=ocscrew_coin_slot_radius, h=ocscrew_coin_slot_thickness, $fn=128, anchor=BACK) {
                        fwd(ocscrew_flat_slot_height_offset)
                          attach(BACK, BOTTOM)
                            prismoid(
                              size1=[ocscrew_flat_slot_width, ocscrew_flat_slot_start_thickness],
                              size2=[undef, ocscrew_flat_slot_end_thickness],
                              h=ocscrew_flat_slot_height - ocscrew_coin_slot_height + ocscrew_flat_slot_height_offset,
                              xang=[90, 90]
                            );
                        left(ocscrew_coin_slot_width / 2)
                          attach(BACK, BACK, inside=true)
                            cuboid([ocscrew_coin_slot_width, ocscrew_coin_slot_radius, ocscrew_coin_slot_thickness]);
                      }
            }
}
