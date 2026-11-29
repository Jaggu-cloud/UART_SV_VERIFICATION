class packet;
  rand bit [7:0]data_in;
  rand bit start;
  bit stop_error;
  bit parity_error;
  bit tx_busy;
  bit rx_busy;
  bit [7:0]data_out;
endclass


