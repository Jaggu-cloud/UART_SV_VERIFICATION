module tx_piso(
    input clk,rst,load,shift,
    input [7:0]data_in,
    output tx_out
  );
  reg [7:0]temp;
  always @(posedge clk or posedge rst)begin
    if(rst)
      temp<=8'd0;
    else if(load)
      temp<=data_in;
    else if(shift)
      temp<={1'b0,temp[7:1]};
  end

  assign tx_out=temp[0];
endmodule

