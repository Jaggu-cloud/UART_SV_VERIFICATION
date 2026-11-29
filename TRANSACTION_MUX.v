module mux(
    input [1:0]mux_select,
    input data_in,
    input parity_in,
    output reg tx_out
  );
  always @(*)begin
    case(mux_select)
      2'b00:tx_out=0;
      2'b01:tx_out=data_in;
      2'b10:tx_out=parity_in;
      2'b11:tx_out=1;
    endcase
  end
endmodule

