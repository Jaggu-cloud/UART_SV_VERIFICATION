class monitor;
  packet pkt;
  mailbox mbx;
  virtual intf vif;

  function new(mailbox mbx,virtual intf vif);
    this.mbx=mbx;
    this.vif=vif;
  endfunction

  task run();
    forever begin
      @(negedge vif.rx_busy);
      //@(posedge vif.clk1 or posedge vif.clk2);
      pkt=new;
      pkt.data_in=vif.data_in;
      pkt.start=vif.start;
      pkt.stop_error=vif.stop_error;
      pkt.parity_error=vif.parity_error;
      pkt.tx_busy=vif.tx_busy;
      pkt.rx_busy=vif.rx_busy;
      pkt.data_out=vif.data_out;

      mbx.put(pkt);
      $display("MON");
    end
  endtask
endclass

