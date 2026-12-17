module ALU_v2 #(
    parameter bits = 4
)(
// data input
    input [bits-1:0] A,
    input [bits-1:0] B,

//control signals
    input clk,
    input [3:0] select,
    input excute,
    input c_out,
    input A_write,
    input B_write,

// Data ouput
    output reg [bits-1:0] C

);

initial begin
    C <= 0;
end

    reg [bits-1:0] Select_reg;
    reg [bits-1:0] C_reg;
    reg [bits-1:0] A_reg;
    reg [bits-1:0] B_reg;

    always @(posedge clk) begin
        Select_reg <= select;
        if (excute) begin
            if (Select_reg == 4'b0000) begin
                C_reg <= A_reg;

            end else if (Select_reg == 4'b0001) begin
                C_reg <= (A_reg + B_reg);

            end else if (Select_reg == 4'b0010) begin
                C_reg <= (A_reg - B_reg);

            end else if (Select_reg == 4'b0011) begin
                C_reg <= (A_reg | B_reg);

            end else if (Select_reg == 4'b0100) begin
                C_reg <= (A_reg & B_reg);

            end else if (Select_reg == 4'b0101) begin
                C_reg <= (~A_reg); 

            end else if (Select_reg == 4'b0110) begin
                C_reg <= (~B_reg); 

            end else if (Select_reg == 4'b0111) begin
                C_reg <= (A_reg ^ B_reg); 

            end else if (Select_reg == 4'b1000) begin
                if (A_reg == B_reg) begin
                    C_reg <= 1;

                end else begin
                    C_reg <= 0;
                end

            end

        end else if (c_out) begin
            C <= C_reg;
        
        end else if (A_write) begin
            A_reg <= A; 

        end else if (B_write) begin
            B_reg <= B;

        end
    end


endmodule