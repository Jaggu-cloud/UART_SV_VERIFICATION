class agent;
  mailbox mbx;
  generator gen;
  driver drv;
  monitor mon;

  function new(mailbox m2sb,virtual intf vif);
    this.mbx=new;
    gen=new(mbx);
    drv=new(mbx,vif);
    mon=new(m2sb,vif);
  endfunction

  task run();
    $display("AGENT");
    fork
      gen.run();
      drv.run();
      mon.run();
    join
  endtask
endclass
