module parity(
    input clk,rst,load,rx_in,
    input [7:0]data,
    output reg parity_error
  );

  wire pgen=^data;

  always @(posedge clk or posedge rst)begin
    if(rst)
      parity_error<=0;
    else if(load)
      parity_error<=(rx_in^pgen);
    else
      parity_error<=0;
  end
endmodule

