module display_mux(
    input clk_display,
    output reg [7:0] display,
    output reg [3:0] enable,
    input [31:0] disp
);

reg [1:0] count = 2'd0;

always @(posedge clk_display) begin
    count <= count + 1'b1;
end

always @(posedge clk_display) begin
    case (count)
        2'd0: begin
            enable  <= 4'b1110;
            display <= disp[7:0];
        end
        2'd1: begin
            enable  <= 4'b1101;
            display <= disp[15:8];
        end
        2'd2: begin
            enable  <= 4'b1011;
            display <= disp[23:16];
        end
        2'd3: begin
            enable  <= 4'b0111;
            display <= disp[31:24];
        end
    endcase
end

endmodule