class scoreboard;
  mailbox mbx;
  packet pkt;

  //bit [7:0]temp;
  int pass;
  int fail;


  function new(mailbox mbx);
    this.mbx=mbx;
  endfunction

  task run();
    forever begin
      $display("SB");
      pkt=new;
      mbx.get(pkt);

      if((pkt.data_in==pkt.data_out) && (pkt.stop_error==0) && (pkt.parity_error==0))begin
        pass++;
        $display("PASS");
        $display("DATA_IN=%b",pkt.data_in);
        $display("DATA_OUT=%b",pkt.data_out);
      end
      else begin
        fail++;
        $display("FAIL");
        $display("DATA_IN=%b",pkt.data_in);
        $display("DATA_OUT=%b",pkt.data_out);
      end
    end
  endtask
endclass

