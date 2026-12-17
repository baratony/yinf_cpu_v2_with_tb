module Memory_v2 #(
    parameter bits = 2
)( 
    input clk,
    input excute,
    input r_enable,
    input w_enable,
    input [bits-1:0] adr,
    input [bits-1:0] data,

    output reg [bits-1:0] out
);

initial begin
    out <= 0;
end

    reg [bits-1:0] mem [0:(1<<bits)-1];


    always @(posedge clk) begin
        if (excute) begin 
            if (w_enable) begin
                mem[adr] <= data;
            
            end else if (r_enable) begin
                out <= mem[adr];
            end
        end
    end

endmodule