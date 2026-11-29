class driver;
  mailbox mbx;
  packet pkt;
  virtual intf vif;

  function new(mailbox mbx,virtual intf vif);
    this.mbx = mbx;
    this.vif = vif;
  endfunction

  task run();
    forever begin
      mbx.get(pkt);
      wait(vif.tx_busy==0);
      wait(vif.rx_busy==0);

      @(negedge vif.clk1);

      vif.data_in<=pkt.data_in;
      vif.start<=1'b1;

      @(negedge vif.clk1);

      vif.start<=1'b0;

      wait(vif.tx_busy==1);
     // wait(vif.tx_busy==0);
      wait(vif.rx_busy==1);
      wait(vif.rx_busy==0);
      @(negedge vif.clk1);

      $display("DRIVER");
    end
  endtask
endclass

