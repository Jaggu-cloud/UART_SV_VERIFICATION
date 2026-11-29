`timescale 1ns/1ps
`include "tx_top.v"
module tb;
   reg clk;
   reg rst;
   reg start;
   reg [7:0] data_in;

   wire tx_out;
   wire tx_busy;
   tx_top dut (.clk(clk),.rst(rst),.start(start),.data_in(data_in),.tx_out(tx_out),.tx_busy(tx_busy));
    
   always #10 clk = ~clk;
   
   initial begin
     clk=0;
     rst=1;
    // start=0;
    // data_in=8'd0;

     #100;
     rst=0;
     //data 1
     wait(tx_busy==0);
     start=1;
     @(posedge clk);
     start=0;
     data_in=8'b10110101;
     wait(tx_busy==1);
    
     wait(tx_busy==0);
     data_in=8'b11001100;
     start=1;
     @(posedge clk);
     start=0;
     wait(tx_busy==1);

     wait(tx_busy==0);
     data_in=8'b11110000;
     start=1;
     @(posedge clk);
     start=0;
     wait(tx_busy==1);

     wait(tx_busy==0);
     data_in=8'b11000011;
     start=1;
     @(posedge clk);
     start=0;
     wait(tx_busy==1);

     wait(tx_busy==0);

     $display("ALL COMPLETED");
     $finish;
   end

     initial begin
    $monitor("TIME=%0t | rst=%b|start=%b| data=%b|tx_busy=%b|tx_out=%b",$time,rst,start,data_in,tx_busy,tx_out);
     //$monitor("tx_out=%b",tx_out);

   end
 endmodule

