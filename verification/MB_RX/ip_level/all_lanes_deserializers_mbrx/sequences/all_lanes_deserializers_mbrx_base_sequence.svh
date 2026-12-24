`ifndef ALL_LANES_DESERIALIZERS_MBRX_BASE_SEQUENCE_SVH
`define ALL_LANES_DESERIALIZERS_MBRX_BASE_SEQUENCE_SVH

class all_lanes_deserializers_mbrx_base_sequence extends uvm_sequence #(all_lanes_deserializers_mbrx_sequence_item);
  `uvm_object_utils(all_lanes_deserializers_mbrx_base_sequence)
  `uvm_declare_p_sequencer(all_lanes_deserializers_mbrx_sequencer)
  all_lanes_deserializers_mbrx_sequence_item req;

  function new(string name = "all_lanes_deserializers_mbrx_base_sequence");
    super.new(name);
  endfunction

  task body();
    // TODO: Implement sequence body
    // e.g. req = all_lanes_deserializers_mbrx_sequence_item::type_id::create("req");
    // start_item(req);
    // if (!req.randomize() with { ... }) `uvm_error("SEQ", "Randomization failed")
    // finish_item(req);
    `uvm_do_with(req,{ RST_n==0;})
    p_sequencer.seqr_aport.write(req);

    repeat(FRAME_LENGTH)begin
      `uvm_do_with(req,{RST_n==1; Deserializer_EN1==1; Deserializer_EN2==1;})
      p_sequencer.seqr_aport.write(req);
    end
    `uvm_do_with(req,{RST_n==1; Deserializer_EN1==0; Deserializer_EN2==0;})
      p_sequencer.seqr_aport.write(req);

    repeat(FRAME_LENGTH)begin
      `uvm_do_with(req,{RST_n==1; Deserializer_EN1==1; Deserializer_EN2==0;})
      p_sequencer.seqr_aport.write(req);
    end
    `uvm_do_with(req,{RST_n==1; Deserializer_EN1==0; Deserializer_EN2==0;})
      p_sequencer.seqr_aport.write(req);

    repeat(FRAME_LENGTH)begin
      `uvm_do_with(req,{RST_n==1; Deserializer_EN1==0; Deserializer_EN2==1;})
      p_sequencer.seqr_aport.write(req);
    end
    `uvm_do_with(req,{RST_n==1; Deserializer_EN1==0; Deserializer_EN2==0;})
      p_sequencer.seqr_aport.write(req);

    //back to back
    repeat(FRAME_LENGTH*3)begin
      `uvm_do_with(req,{RST_n==1; Deserializer_EN1==1; Deserializer_EN2==1;})
      p_sequencer.seqr_aport.write(req);
    end
    //asserting rst/de-asserting enable midway
    repeat(75)begin
      `uvm_do_with(req,{RST_n dist { 1:=75, 0:=25};
                        Deserializer_EN1 dist {1:=75, 0:=25};
                        Deserializer_EN2 dist {1:=75, 0:=25};})
      p_sequencer.seqr_aport.write(req);
    end



  endtask
endclass

`endif // ALL_LANES_DESERIALIZERS_MBRX_BASE_SEQUENCE_SVH
