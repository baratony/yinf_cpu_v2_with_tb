module Counter_v2 #(
    parameter bits = 4
)(
    input clk,
    input inc,
    input rst,
    input load_signal,
    input [bits-1:0] load_pins,
    output reg [bits-1:0] out
);
  
initial begin
    out <= 0;
end


    always @(posedge clk) begin
        if (rst) begin
            out <= 0;
        end else if (load_signal) begin
            out <= load_pins;
        end else if (inc) begin
            out <= out + 1;
        end
    end

endmodule
