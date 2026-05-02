module pn_seq_generator (
    input clk,
    input reset,
    output reg pn_out
);

    reg [9:0] lfsr;  // 10-bit register

    wire feedback;

    // Polynomial: x^10 + x^3 + 1
    assign feedback = lfsr[9] ^ lfsr[2];

    always @(posedge clk or posedge reset) begin
        if (reset)
            lfsr <= 10'b0000000001;  // non-zero seed
        else
            lfsr <= {lfsr[8:0], feedback};
    end

    always @(*) begin
        pn_out = lfsr[9];  // output MSB
    end

endmodule
