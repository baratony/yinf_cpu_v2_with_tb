module top_v3 #(
    parameter bits = 8
)(

// Inputs
    input clk,

// Outputs
    output reg [bits-1:0] Out,
    output reg [3:0] Monitor_Out

);


// Genral Purpose Components
    reg [3:0] Current_Instruction;
    reg [bits-1:0] Current_Data;
    reg [3:0] Monitor;
    wire [bits-1:0] ROM_adress_out;
    reg [bits+3:0] Program [0:2**bits];
    reg CPU_enable;
    reg [bits+3:0] Command;
    wire [3:0] Instruction_in = Command[bits+3:bits];
    wire [bits-1:0] Data_in = Command[bits:0];


// State Reg
    reg [2:0] high_level_state;
    reg [3:0] low_level_state;

// High level States
    localparam Fetch = 3'b000;
    localparam Decode = 3'b001;
    localparam Excute = 3'b010;
    localparam Excute2 = 3'b011;
    localparam Clear = 3'b100;

// Low level States
    localparam Nopp = 4'b0000;
    localparam LoadA = 4'b0001;
    localparam LoadB = 4'b0010;
    localparam Store = 4'b0011;
    localparam Jump = 4'b0100;
    localparam IfJump = 4'b0101;
    localparam Halt = 4'b0110;
    localparam Output = 4'b0111;
    localparam Add = 4'b1000;
    localparam Sub = 4'b1001;
    localparam NotA = 4'b1010;
    localparam NotB = 4'b1011;
    localparam XOR = 4'b1100;
    localparam AND = 4'b1101;
    localparam OR = 4'b1110;
    localparam LoadNum = 4'b1111;


// Counter Control Pins
    reg inc;
    reg rst;
    reg load_signal;
    // Data in
    reg [bits-1:0] Counter_load_pins;

// ALU Control Pins
    reg ALU_excute;
    reg c_out;
    reg A_write;
    reg B_write;
    // Data in
    reg [3:0] ALU_select;
    reg [bits-1:0] A;
    reg [bits-1:0] B;
    // Data out
    wire [bits-1:0] C;
    
// RAM Control Pins
    reg RAM_excute;
    reg r_enable;
    reg w_enable;
    // Data in
    reg [bits-1:0] RAM_adr;
    reg [bits-1:0] RAM_data;
    // Data out
    wire [bits-1:0] RAM_out; 


// Counter 
    Counter_v2 Counter (
        .clk(clk),
        .inc(inc),
        .rst(rst),
        .load_signal(load_signal),
        .load_pins(Counter_load_pins),
        .out(ROM_adress_out)
    );
    defparam Counter.bits = bits;

// ALU 
    ALU_v2 ALU (
        .clk(clk),
        .A(A),
        .B(B), 
        .select(ALU_select),
        .excute(ALU_excute),
        .c_out(c_out),
        .A_write(A_write),
        .B_write(B_write),
        .C(C)
    );
    defparam ALU.bits = bits;

// RAM
    Memory_v2 RAM (
        .clk(clk),
        .excute(RAM_excute),
        .r_enable(r_enable),
        .w_enable(w_enable),
        .adr(RAM_adr),
        .data(RAM_data),
        .out(RAM_out)
    );
    defparam RAM.bits = bits;


// Initlize 
initial begin
    // Counter
    inc <= 1;
    rst <= 0;
    Counter_load_pins <= 0;
    load_signal <= 0;

    // ALU
    A <= 0;
    B <= 0;
    ALU_select <= 0;
    ALU_excute <= 0;
    c_out <= 0;
    A_write <= 0;
    B_write <= 0;

    // RAM
    RAM_excute <= 0;
    r_enable <= 0;
    w_enable <= 0;
    RAM_adr <= 0;
    RAM_data <= 0;

    // State
    high_level_state <= Fetch;

    //Program
    $readmemb("program.bin", Program);

    // Other
    Monitor <= 0;
    CPU_enable <= 1;
end


// Main Loop
    always @(posedge clk) begin
        Monitor_Out <= ~Monitor;
        Command <= Program[ROM_adress_out];


        if (CPU_enable) begin

            case(high_level_state)
    
                Fetch: begin
                    Current_Instruction <= Instruction_in;
                    Current_Data <= Data_in;
                    high_level_state <= Decode;
                    inc <= 0; 
                end

                Decode: begin
                    if (Current_Instruction == LoadA) begin
                        low_level_state <= LoadA;

                        RAM_adr <= Current_Data;
                        r_enable <= 1;
                        A_write <= 1;
                        RAM_excute <= 1;

                        high_level_state <= Excute;

                    end else if (Current_Instruction == LoadB) begin
                        low_level_state <= LoadB;

                        RAM_adr <= Current_Data;
                        r_enable <= 1;
                        B_write <= 1;
                        RAM_excute <= 1;

                        high_level_state <= Excute;

                    end else if (Current_Instruction == Store) begin
                        Monitor <= 4'b0011;
                        low_level_state <= Store;

                        c_out <= 1;
                        w_enable <= 1;
                        RAM_adr <= Current_Data;;

                        high_level_state <= Excute;

                    end else if (Current_Instruction == Jump) begin
                        low_level_state <= Jump;

                        load_signal <= 1;

                        RAM_excute <= 1;
                        RAM_adr <= Current_Data;
                        r_enable <= 1;

                        high_level_state <= Excute;

                    end else if (Current_Instruction == IfJump) begin
                        low_level_state <= IfJump;

                        ALU_select <= 4'b1000;
                        ALU_excute <= 1;
                        c_out <= 1;

                        Counter_load_pins <= Current_Data;
                        load_signal <= 1;
                        RAM_excute <= 1;

                        high_level_state <= Excute;

                    end else if (Current_Instruction == Halt) begin
                        CPU_enable <= 0;

                    end else if (Current_Instruction == Output) begin
                        low_level_state <= Output;

                        r_enable <= 1;
                        RAM_adr <= Current_Data;
                        RAM_excute <= 1;

                        high_level_state <= Excute;

                    end else if (Current_Instruction == Add) begin
                        low_level_state <= Add;

                        ALU_excute <= 1;
                        ALU_select <= 4'b0001;

                        high_level_state <= Excute;

                    end else if (Current_Instruction == Sub) begin
                        low_level_state <= Sub;

                        ALU_excute <= 1;
                        ALU_select <= 4'b0010;

                        high_level_state <= Excute;

                    end else if (Current_Instruction == NotA) begin
                        low_level_state <= NotA;

                        ALU_select <= 4'b0101;
                        ALU_excute <= 1;

                        high_level_state <= Excute;

                    end else if (Current_Instruction == NotB) begin
                        low_level_state <= NotB;

                        ALU_excute <= 1;
                        ALU_select <= 4'b0110;
                    
                        high_level_state <= Excute;

                    end else if (Current_Instruction == XOR) begin
                        low_level_state <= XOR;

                        ALU_excute <= 1;
                        ALU_select <= 4'b0111;

                        high_level_state <= Excute;

                    end else if (Current_Instruction == AND) begin
                        low_level_state <= AND;

                        ALU_excute <= 1;
                        ALU_select <= 4'b0100;

                        high_level_state <= Excute;

                    end else if (Current_Instruction == OR) begin
                        low_level_state <= OR;

                        ALU_excute <= 1;
                        ALU_select <= 4'b0011;

                        high_level_state <= Excute;

                    end else if (Current_Instruction == LoadNum) begin
                        low_level_state <= LoadNum;

                        A <= Current_Data;
                        A_write <= 1;

                        high_level_state <= Excute;

                    end else begin
                        inc <= 1;
                        high_level_state <= Fetch;

                    end
                end

                Excute: begin
                    case(low_level_state)

                        LoadA: begin
                            high_level_state <= Excute2;
                        end

                        LoadB: begin
                            high_level_state <= Excute2;
                        end

                        Store: begin
                            high_level_state <= Excute2;
                        end

                        Jump: begin
                            high_level_state <= Excute2;
                        end

                        IfJump: begin
                            high_level_state <= Excute2;
                        end

                        Output: begin
                            high_level_state <= Excute2;
                        end

                        Add: begin
                            high_level_state <= Clear;
                        end

                        Sub: begin
                            high_level_state <= Clear;
                        end

                        NotA: begin
                            high_level_state <= Clear;
                        end

                        NotB: begin
                            high_level_state <= Clear;
                        end

                         XOR: begin
                            high_level_state <= Clear;
                         end

                        AND: begin
                            high_level_state <= Clear;
                        end

                        OR: begin
                            high_level_state <= Clear;
                        end

                        LoadNum: begin
                            Monitor <= 4'b0101;
                            A_write <= 0;
                            A <= 0;
                            inc <= 1;
                            high_level_state <= Fetch;
                        end

                    endcase
                end

                Excute2: begin
                   case(low_level_state)

                        LoadA: begin
                            A <= RAM_out;
                            high_level_state <= Clear;
                        end

                        LoadB: begin
                            B <= RAM_out;
                            high_level_state <= Clear;
                        end

                        Store: begin
                            RAM_data <= C;
                            RAM_excute <= 1;
                            high_level_state <= Clear;
                        end

                        Jump: begin
                            Counter_load_pins <= RAM_out;
                            load_signal <= 1;
                            high_level_state <= Clear;
                        end

                        IfJump: begin
                            if (C == 1) begin
                                Counter_load_pins <= RAM_out;
                                load_signal <= 1;
                                high_level_state <= Clear;

                            end else begin
                                high_level_state <= Clear;
                            end
                        end

                        Output: begin
                            Out <= RAM_out;
                            high_level_state <= Clear;
                        end

                    endcase
                end

                Clear: begin
                    case (low_level_state)

                        LoadA: begin
                            RAM_excute <= 0;
                            r_enable <= 0;
                            RAM_adr <= 0;
                            A_write <= 0;
                            inc <= 1;
                            high_level_state <= Fetch;
                        end

                        LoadB: begin
                            RAM_excute <= 0;
                            r_enable <= 0;
                            RAM_adr <= 0;
                            B_write <= 0;
                            inc <= 1;
                            high_level_state <= Fetch;
                        end

                        Store: begin
                            RAM_data <= 0;
                            c_out <= 0;
                            RAM_excute <= 0;
                            RAM_adr <= 0;
                            w_enable <= 0;
                            inc <= 1;
                            high_level_state <= Fetch;
                        end

                        Jump begin
                            RAM_excute <= 0;
                            RAM_adr <= 0;
                            r_enable <= 0;
                            load_signal <= 0;
                            Counter_load_pins <= 0;
                            inc <= 1;
                            high_level_state <= Fetch;
                        end

                        IfJump: begin
                            ALU_excute <= 0;
                            ALU_select <= 0;
                            c_out <= 0;
                            load_signal <= 0;
                            Counter_load_pins <= 0;
                            RAM_excute <= 0;
                            RAM_adr <= 0;
                            r_enable <= 0;
                            inc <= 1;
                            high_level_state <= Fetch;
                        end

                        Add: begin
                            ALU_excute <= 0;
                            ALU_select <= 0;
                            inc <= 1;
                            high_level_state <= Fetch;
                        end

                        Sub: begin
                            ALU_excute <= 0;
                            ALU_select <= 0;
                            inc <= 1;
                            high_level_state <= Fetch;
                        end

                        NotA: begin
                            ALU_excute <= 0;
                            ALU_select <= 0;
                            inc <= 1;
                            high_level_state <= Fetch;
                        end

                        NotB: begin
                            ALU_excute <= 0;
                            ALU_select <= 0;
                            inc <= 1;
                            high_level_state <= Fetch;
                        end

                        XOR: begin
                            ALU_excute <= 0;
                            ALU_select <= 0;
                            inc <= 1;
                            high_level_state <= Fetch;
                        end

                        AND: begin
                            ALU_excute <= 0;
                            ALU_select <= 0;
                            inc <= 1;
                            high_level_state <= Fetch;
                        end

                        OR: begin
                            ALU_excute <= 0;
                            ALU_select <= 0;
                            inc <= 1;
                            high_level_state <= Fetch;
                        end

                        Output: begin
                            Monitor <= 4'b1000;
                            r_enable <= 0;
                            RAM_adr <= 0;
                            RAM_excute <= 0;
                            inc <= 1;
                            high_level_state <= Fetch;
                        end

                    endcase
                end

            endcase
        end
    end

endmodule


                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          