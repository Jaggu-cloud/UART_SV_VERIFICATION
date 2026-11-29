module tx_gen(
    input clk,rst,parity_load,
    input [7:0]parity_in,
    output reg parity_out
  );

  always @(posedge clk or posedge rst)begin
    if(rst)
      parity_out<=8'd0;
    else if(parity_load)
      parity_out<=^(parity_in);
  end
endmodule

