`ifndef TX_CONTROLLER_SUBSCRIBER_SVH
`define TX_CONTROLLER_SUBSCRIBER_SVH

class TX_Controller_subscriber extends uvm_subscriber #(TX_Controller_mon_sequence_item);
  `uvm_component_utils(TX_Controller_subscriber)

  // Handle to the transaction currently being sampled.
  TX_Controller_mon_sequence_item cov_tr;

  TX_Controller_mon_sequence_item previous;
  typedef enum bit [2:0] {IDLE, RESERVED, VALTRAIN, PERLANE, LFSR, ACTIVE} opcode_class_e;

  covergroup TX_Controller_cg;
    option.per_instance = 1;

    cp_opcode: coverpoint cov_tr.Opcode_Synch;
    cp_reset: coverpoint cov_tr.RST_n;
    cp_start: coverpoint cov_tr.Start_LTSM_Synch;
    cp_width: coverpoint cov_tr.width_degrade_LTSM_Synch;
    cp_done: coverpoint {cov_tr.Done_1, cov_tr.Done_2, cov_tr.Done_3};
    cp_fifo_empty: coverpoint {cov_tr.EMPTY, cov_tr.EMPTY_2};
    cp_mode: coverpoint {cov_tr.VALTRAIN_EN, cov_tr.PerLaneID_EN,
                         cov_tr.PN_EN, cov_tr.BYTE_MAP_EN, cov_tr.Scramble_EN};
    cp_select: coverpoint {cov_tr.SEL_1, cov_tr.SEL_2, cov_tr.SEL_5};
    cp_transfer: coverpoint {cov_tr.End_LTSM, cov_tr.RD_EN, cov_tr.RD_EN_2};
  endgroup : TX_Controller_cg

  function new(string name = "TX_Controller_subscriber", uvm_component parent = null);
    super.new(name, parent);
    TX_Controller_cg = new();
  endfunction : new

  function opcode_class_e classify_opcode(logic [4:0] opcode);
    case (opcode)
      5'd5, 5'd8, 5'd13, 5'd14: return VALTRAIN;
      5'd6, 5'd7: return PERLANE;
      5'd9, 5'd15, 5'd16, 5'd17, 5'd18, 5'd19: return LFSR;
      5'd22: return ACTIVE;
      default: return opcode >= 5'd25 ? RESERVED : IDLE;
    endcase
  endfunction

  function void sample_command(TX_Controller_mon_sequence_item current);
    opcode_class_e command;
    logic [3:0] expected_mode;
    logic [1:0] expected_grant;
    bit response_matches;
    bit grant_matches;

    // FIFO grants are visible in the command sample. Mode enables appear one sample later.
    if (previous == null || previous.RST_n !== 1'b1 || current.RST_n !== 1'b1 ||
        {previous.VALTRAIN_EN, previous.PerLaneID_EN, previous.PN_EN,
         previous.BYTE_MAP_EN, previous.End_LTSM} !== 5'b0 ||
        $isunknown({previous.Opcode_Synch, previous.Start_LTSM_Synch,
                    previous.width_degrade_LTSM_Synch, previous.EMPTY, previous.EMPTY_2}))
      return;

    command = classify_opcode(previous.Opcode_Synch);
    expected_mode = 4'b0;
    expected_grant = 2'b0;
    case (command)
      VALTRAIN: expected_mode[3] = previous.Start_LTSM_Synch;
      PERLANE: expected_mode[2] = previous.Start_LTSM_Synch &&
                                  previous.width_degrade_LTSM_Synch != 2'b00;
      LFSR: expected_mode[1] = previous.Start_LTSM_Synch &&
                               previous.width_degrade_LTSM_Synch != 2'b00;
      ACTIVE: if (previous.width_degrade_LTSM_Synch != 2'b00) begin
        expected_grant = {!previous.EMPTY, previous.EMPTY && !previous.EMPTY_2};
        expected_mode[0] = |expected_grant;
      end
      default: ;
    endcase

    response_matches = {current.VALTRAIN_EN, current.PerLaneID_EN,
                        current.PN_EN, current.BYTE_MAP_EN} === expected_mode;
    grant_matches = {previous.RD_EN, previous.RD_EN_2} === expected_grant;
    if (!response_matches || !grant_matches)
      `uvm_error("TXC_COMMAND", $sformatf("Expected mode %b and grant %b. Command: %s. Response: %s",
        expected_mode, expected_grant, previous.convert2string(), current.convert2string()))
  endfunction

  function void write(TX_Controller_mon_sequence_item t);
    if (t == null) begin
      `uvm_error("TX_CONTROLLER_COV", "Received a null transaction")
      return;
    end
    cov_tr = t;
    TX_Controller_cg.sample();
    sample_command(t);
    previous = t;
  endfunction : write

endclass : TX_Controller_subscriber

`endif // TX_CONTROLLER_SUBSCRIBER_SVH
