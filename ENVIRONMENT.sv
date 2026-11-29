class environment;
  agent agt;
  scoreboard sb;
  mailbox mbx;
  virtual intf vif;

  function new(virtual intf vif);
    this.vif=vif;
    this.mbx=new;
    agt=new(mbx,vif);
    sb=new(mbx);
  endfunction

  task run();
    fork
      agt.run();
      sb.run();
    join
    $display("ENV");
  endtask
endclass

