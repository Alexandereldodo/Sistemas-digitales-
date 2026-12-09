module top(
input clk,
input [3:0]col,
output [3:0]rows,
//output clave_bien,
output servo_pwm,
output clave_mal,
output [7:0]display,
output [3:0]enable
);

wire clk_out;
wire clk_1hz;
wire clk_display;
wire [4:0]key;
wire keypad_pressed;
wire [31:0]disp;


////////////fsm
wire check,correct,timer_done,close,force_lock,rst;
wire [2:0]state;

wire clave_bien;

clock_divider clock_divider(
.clk(clk),
.clk_1hz(clk_1hz),
.clk_out(clk_out),
.clk_display(clk_display)
);

keypad keypad(
.clk_out(clk_out),
.col(col),
.rows(rows),
.keypad_pressed(keypad_pressed),
.key(key)
);

display_mux display_mux(
.clk_display(clk_display),
.disp(disp),
.enable(enable),
.display(display)
);

screen screen(
.clk_out(clk_out),
.keypad_pressed(keypad_pressed),
.clk_1hz(clk_1hz),
.disp(disp),
.clave_bien(clave_bien),
.clave_mal(clave_mal),
.key(key),
.state(state),
.check(check),
.correct(correct),
.close(close),
.rst(rst),
.force_lock(force_lock),
.timer_done(timer_done)
);

servo servo(
.clk(clk),
.clave_bien(clave_bien),
.servo_pwm(servo_pwm)
);

safe_fsm safe_fsm(
.clk_out(clk_out),
.state(state),
.check(check),
.correct(correct),
.close(close),
.rst(rst),
.force_lock(force_lock),
.timer_done(timer_done)

);


endmodule