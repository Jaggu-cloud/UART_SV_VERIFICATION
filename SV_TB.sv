`timescale 1ns/1ps
`include "uart_top.v"
`include "interface.sv"
`include "packet.sv"
`include "generator.sv"
`include "driver.sv"
`include "monitor.sv"   
`include "agent.sv"
`include "scorebaord.sv"
`include "environment.sv"
`include "program.sv"


module tb;
logic clk1;
logic clk2;

intf vif(clk1,clk2);

uart_top uart(.clk1(vif.clk1),.clk2(vif.clk2),.rst(vif.rst),.data_in(vif.data_in),.start(vif.start),.stop_error(vif.stop_error),.parity_error(vif.parity_error),.rx_busy(vif.rx_busy),.tx_busy(vif.tx_busy),.data_out(vif.data_out));

test t1(vif);

always #5 clk1=~clk1;
always #10 clk2=~clk2;

initial begin

  vif.rst=1;

  clk1=0;
  clk2=0;
  vif.start=1;
  vif.data_in=8'b00000000;

  #5;
  vif.rst=0;
  wait(vif.tx_busy==0);
  vif.start=0;

  wait(vif.tx_busy==1);
 // vif.data_in=8'b01011010;
  
   /* $display("Expected data = %b",vif.data_in);
    $display("Received data = %b", vif.data_out);
    $display("Stop error    = %b", vif.stop_error);
    $display("Parity error  = %b", vif.parity_error);*/

  wait(vif.rx_busy==1);
  wait(vif.rx_busy==0);

  wait(vif.tx_busy==0);
end
initial begin

    $monitor("Time=%0t| rst=%b |start=%b |data_in=%b|stop_error=%b|parity_error=%b|rx_busy=%b|tx_busy=%b|data_out=%b|",$time,vif.rst,vif.start,vif.data_in,vif.stop_error,vif.parity_error,vif.rx_busy,vif.tx_busy,vif.data_out);

  end

endmodule

