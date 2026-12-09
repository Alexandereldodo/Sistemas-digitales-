module clock_divider(
input clk,
output reg clk_out,
output reg clk_1hz,
output reg clk_display
);




parameter divider_1hz = 27'd50_000_000;  /////clock de 1hz 
parameter divider = 27'd2_500;  /////clock de 20khz para keypad
parameter divider_display = 27'd2_000;  /////clock de 25khz para contador

/*reg [25:0]divider_frecuencia = 26'd0;
parameter clk_in = 26'd50_000_000;*/

reg [26:0] counter_1hz = 27'd0;
reg [26:0] counter = 27'd0;
reg [26:0] counter_display = 27'd0;


 /////divisor de reloj para contador
  always @(posedge clk) begin
    counter_1hz <= counter_1hz + 27'd1;
    if (counter_1hz >= (divider_1hz - 1)) counter_1hz <= 27'd0;
    clk_1hz <= (counter_1hz < divider_1hz / 2) ? 1'b1 : 1'b0;
  end  ///clock divider

 /////divisor de reloj keypad
  always @(posedge clk) begin
    counter <= counter + 27'd1;
    if (counter >= (divider - 1)) counter <= 27'd0;
    clk_out <= (counter < divider / 2) ? 1'b1 : 1'b0;
  end  ///clock divider

 always @(posedge clk) begin
    counter_display <= counter_display + 27'd1;
    if (counter_display >= (divider_display - 1)) counter_display <= 27'd0;
    clk_display <= (counter_display < divider_display / 2) ? 1'b1 : 1'b0;
  end  ///clock divider de display
//prueba


endmodule