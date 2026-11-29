/*`timescale 1ns/1ps
`include "uart_top.v"

module tb;
  reg clk1,clk2,rst;
  reg [7:0]data_in;
  reg start;
  wire stop_error,parity_error,rx_busy;
  wire tx_busy;
  wire [7:0]data_out;

  uart_top top(.clk1(clk1),.clk2(clk2),.rst(rst),.data_in(data_in),.start(start),.stop_error(stop_error),.parity_error(parity_error),.rx_busy(rx_busy),.tx_busy(tx_busy),.data_out(data_out));

  always #5 clk1=~clk1;
  always #10 clk2=~clk2;

  initial begin
    rst=1;
    clk1=0;
    clk2=0;
    data_in=0;
    start=0;
    //data_out=0;

    data_in=8'b10110101;

    #5;
    rst=0;
    start=1;
    @(negedge clk1);
    start=1;
    @(negedge clk1);
    start=0;
    wait(tx_busy==0);
   $display("Expected data = %b", data_in);
    $display("Received data = %b", data_out);
    $display("Stop error    = %b", stop_error);
    $display("Parity error  = %b", parity_error);


    if(data_out==data_in && stop_error==0 && parity_error==0)
      $display("PASS");
    else
      $display("FAILL");

    $finish;
  end
  initial begin

    $monitor("Time=%0t| rst=%b |start=%b |data_in=%b|stop_error=%b|parity_error=%b|rx_busy=%b|tx_busy=%b|data_out=%b|",$time,rst,start,data_in,stop_error,parity_error,rx_busy,tx_busy,data_out);

  end
endmodule*/


`timescale 1ns/1ps
`include "uart_top.v"

module tb;

  reg clk1, clk2, rst;
  reg [7:0] data_in;
  reg start;

  wire stop_error, parity_error, rx_busy;
  wire tx_busy;
  wire [7:0] data_out;

  uart_top top (
    .clk1(clk1),
    .clk2(clk2),
    .rst(rst),
    .data_in(data_in),
    .start(start),
    .stop_error(stop_error),
    .parity_error(parity_error),
    .rx_busy(rx_busy),
    .tx_busy(tx_busy),
    .data_out(data_out)
  );

  always #5 clk1 = ~clk1;
  always #10 clk2 = ~clk2;

  // Task for UART transmission
  task send_data(input [7:0] tx_data);
  begin

    data_in = tx_data;

    // Give start pulse
    @(negedge clk1);
    start = 1;

    @(negedge clk1);
    start = 0;

    // Wait for transmitter busy
    wait(tx_busy == 1);

    // Wait for receiver to start
    wait(rx_busy == 1);

    // Wait for receiver completion
    wait(rx_busy == 0);

    #1;

    $display("--------------------------------");
    $display("Expected Data = %b", tx_data);
    $display("Received Data = %b", data_out);
    $display("Stop Error    = %b", stop_error);
    $display("Parity Error  = %b", parity_error);

   /* if(data_out == tx_data &&
       stop_error == 0 &&
       parity_error == 0)
      $display("PASS");
    else
      $display("FAIL");

    $display("--------------------------------");*/

    // Wait until transmitter is idle
    wait(tx_busy == 0);

  end
  endtask

  initial begin

    clk1 = 0;
    clk2 = 0;
    rst = 1;
    data_in = 0;
    start = 0;

    #20;
    rst = 0;

    // First transmission
    send_data(8'b10110101);

    // Second transmission
    send_data(8'b00000000);

    // Third transmission
    send_data(8'b11111111);

    // Fourth Data
    send_data(8'b10101010);

    // Fifth Data
    send_data(8'b01010101);

    // Sixth Data
    send_data(8'b11110000);

    // Seventh Data
    send_data(8'b00001111);

    $display("ALL TRANSACTIONS COMPLETED");

    #20;
    $finish;

  end

  initial begin
    $monitor( "Time=%0t | rst=%b | start=%b | data_in=%b | stop_error=%b | parity_error=%b | rx_busy=%b | tx_busy=%b | data_out=%b", $time, rst, start, data_in, stop_error,parity_error, rx_busy, tx_busy, data_out);
  end

endmodule

