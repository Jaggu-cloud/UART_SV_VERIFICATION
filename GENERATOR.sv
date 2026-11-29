class generator;
  packet pkt;
  mailbox mbx;

  function new(mailbox mbx);
    this.mbx=mbx;
  endfunction

  task run();
    repeat(10)begin
      pkt=new();
     // pkt.data_in=8'b01011010;
      pkt.randomize();
      mbx.put(pkt);
      $display("GEN");
    end
  endtask
endclass

