`ifndef MBRX_TOP_ENV_CFG_OBJ_SVH
`define MBRX_TOP_ENV_CFG_OBJ_SVH

class mbrx_top_env_cfg_obj extends uvm_object;
  `uvm_object_utils(mbrx_top_env_cfg_obj)

  // ---- Reused MBCLK Leaf Virtual Interfaces ----
  virtual Enable_Generator_MBRX_if#(16, 8)                    en_gen_vif;
  virtual per_lane_mbrx_if#(16)                               per_lane_vif;
  virtual valid_checker_mbrx_vc_if#(8)                        vchk_vif;
  virtual All_Lanes_LFSR_MBRX_if#(23, 16)                     lfsr_vif;
  virtual all_lanes_deserializers_mbrx_if#(8, 16, 128)        deser_vif;

  // ---- Reused LCLK Output & Sync Virtual Interfaces ----
  virtual Demapper_MBRX_lclk_out_if#(128, 64)                 demapper_lclk_vif;
  virtual toggle_synchronizer_slow_if#()                      vfe_sync_vif;
  virtual toggle_synchronizer_slow_if#()                      detec_sync_vif;
  virtual data_sync_ra_mbrx_if#(16)                           data_sync_ra_vif;
  virtual mbrx_top_err_thresh_faulty_if#(16, 16)              err_thresh_vif;

  // ---- Feature / Sub-Env Enable Switches ----
  bit has_top_scoreboard  = 1'b1;
  bit has_top_coverage    = 1'b1;
  bit has_en_gen_env      = 1'b1;
  bit has_per_lane_env    = 1'b1;
  bit has_vchk_env        = 1'b1;
  bit has_lfsr_env        = 1'b1;
  bit has_deser_env       = 1'b1;
  bit has_demapper_env    = 1'b1;
  bit has_sync_agents     = 1'b1;
  bit has_err_thresh_agt  = 1'b1;

  // ---- Leaf Scoreboard / Subscriber Switches (enable reused leaf checkers) ----
  bit leaf_has_scoreboard = 1'b1;
  bit leaf_has_coverage   = 1'b1;

  // ---- Active / Passive Modes ----
  uvm_active_passive_enum en_gen_mode     = UVM_ACTIVE;
  uvm_active_passive_enum per_lane_mode   = UVM_ACTIVE;
  uvm_active_passive_enum err_thresh_mode = UVM_ACTIVE;

  function new(string name = "mbrx_top_env_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // MBRX_TOP_ENV_CFG_OBJ_SVH
