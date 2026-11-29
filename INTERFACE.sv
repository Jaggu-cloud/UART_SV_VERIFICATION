interface intf(input logic clk1,input logic clk2);
  logic rst;
  logic [7:0]data_in;
  logic start;
  logic stop_error;
  logic parity_error;
  logic rx_busy;
  logic tx_busy;
  logic [7:0]data_out;

endinterface

