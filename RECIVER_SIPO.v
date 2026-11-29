module sipo(
    input clk,
    input rst,
    input shift,
    input rx_in,
    output reg [7:0]sipo_out
  );

  always @(posedge clk or posedge rst)begin
    if(rst)
      sipo_out<=8'b0;
    else if(shift)
      sipo_out<={rx_in,sipo_out[7:1]};
  end
endmodule

