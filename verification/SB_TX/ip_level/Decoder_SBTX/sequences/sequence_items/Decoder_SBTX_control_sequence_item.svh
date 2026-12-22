`ifndef DECODER_SBTX_CONTROL_SEQUENCE_ITEM_SVH
`define DECODER_SBTX_CONTROL_SEQUENCE_ITEM_SVH

class Decoder_SBTX_control_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(Decoder_SBTX_control_sequence_item)

  // Stimulus fields (driven to the control interface)
  rand logic rst_n;
  rand logic [2:0] state;
  rand logic progress_stop;

  function new(string name = "Decoder_SBTX_control_sequence_item");
    super.new(name);
  endfunction

  // Helper variables
  localparam int unsigned MIN_HOLD_CYCLES = 20;
  static int unsigned state_hold_count = 0;
  static LTSM_state_e prev_state = RESET;
  rand bit is_active_state;

  // -------------------------------------------------------------------------
  // Constraints
  // -------------------------------------------------------------------------
  constraint c_pstop {
    if(!rst_n || (state != ACTIVE)) {
      soft progress_stop == 0;
    }
    else {
      soft progress_stop dist {1'b0:=8, 1'b1:=2};
    }
    
  }

  constraint c_rst_n {
    soft rst_n dist {1'b1:=98, 1'b0:=2};
  }

  constraint c_state {
    soft is_active_state dist {1'b1:=7, 1'b0:=3};
    if (rst_n == 1'b0) {
      soft state == RESET;
    } 
    else if(state_hold_count <= MIN_HOLD_CYCLES) {
      soft state == prev_state;
    }
    else if(is_active_state){
      soft state == ACTIVE;
    }
    else {
      // other states uniformly randomized
      soft state != ACTIVE;
    }
  }

  function void post_randomize;
    if(!rst_n) begin
      prev_state = RESET;
      state_hold_count = 0;
    end
    else if(state == prev_state) begin
      state_hold_count++;
    end
    else begin
      state_hold_count = 1;
      prev_state = LTSM_state_e'(state);
    end
  endfunction

  virtual function string convert2string();
    return $sformatf("Decoder_SBTX_control_seq_item: rst_n=%0b state=0x%0h progress_stop=%0b",
      rst_n, state, progress_stop);
  endfunction
endclass

`endif // DECODER_SBTX_CONTROL_SEQUENCE_ITEM_SVH
