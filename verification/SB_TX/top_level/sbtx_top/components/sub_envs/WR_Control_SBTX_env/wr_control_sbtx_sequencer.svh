`ifndef WR_CONTROL_SBTX_SEQUENCER_SVH
`define WR_CONTROL_SBTX_SEQUENCER_SVH

class wr_control_sbtx_sequencer extends uvm_sequencer #(wr_control_sbtx_sequence_item);
  `uvm_component_utils(wr_control_sbtx_sequencer)

  typedef enum int unsigned {
    PH0_HDR_LO  = 0,
    PH1_HDR_HI  = 1,
    PH2_DATA_LO = 2,
    PH3_DATA_HI = 3
  } asm_phase_e;

  uvm_analysis_port#(wr_control_sbtx_sequence_item) seqr_aport;
  uvm_analysis_port#(wr_control_sbtx_sequence_item) seqr_pkt_aport;

  protected asm_phase_e asm_phase;
  protected wr_control_sbtx_sequence_item asm_pkt;

  function new(string name = "wr_control_sbtx_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seqr_aport     = new("seqr_aport", this);
    seqr_pkt_aport = new("seqr_pkt_aport", this);
    asm_phase      = PH0_HDR_LO;
    asm_pkt        = null;
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  // Assemble 2-cycle (header-only) or 4-cycle (header + data) LCLK packets
  // and publish completed packets via seqr_pkt_aport.
  function void assemble_packet(wr_control_sbtx_sequence_item item);
    if (item == null)
      return;

    if (item.RST_n === 1'b0) begin
      asm_phase = PH0_HDR_LO;
      asm_pkt   = null;
      return;
    end

    if (item.lp_cfg_vld !== 1'b1)
      return;

    case (asm_phase)
      PH0_HDR_LO: begin
        asm_pkt                    = wr_control_sbtx_sequence_item#()::type_id::create("asm_pkt");
        asm_pkt.RST_n              = item.RST_n;
        asm_pkt.lp_cfg_vld         = item.lp_cfg_vld;
        asm_pkt.lp_cfg             = item.lp_cfg;
        asm_pkt.full_header        = 64'h0;
        asm_pkt.data_payload       = 64'h0;
        asm_pkt.full_header[31:0]  = item.lp_cfg;
        asm_pkt.raw_opcode         = item.lp_cfg[4:0];
        asm_pkt.has_data           = (item.lp_cfg[4:0] inside {data_packets});
        asm_phase                  = PH1_HDR_HI;
      end

      PH1_HDR_HI: begin
        asm_pkt.full_header[63:32] = item.lp_cfg;
        if (!asm_pkt.has_data) begin
          seqr_pkt_aport.write(asm_pkt);
          asm_pkt   = null;
          asm_phase = PH0_HDR_LO;
        end else begin
          asm_phase = PH2_DATA_LO;
        end
      end

      PH2_DATA_LO: begin
        asm_pkt.data_payload[31:0] = item.lp_cfg;
        asm_phase                  = PH3_DATA_HI;
      end

      PH3_DATA_HI: begin
        asm_pkt.data_payload[63:32] = item.lp_cfg;
        seqr_pkt_aport.write(asm_pkt);
        asm_pkt   = null;
        asm_phase = PH0_HDR_LO;
      end
    endcase
  endfunction
endclass

`endif // WR_CONTROL_SBTX_SEQUENCER_SVH
