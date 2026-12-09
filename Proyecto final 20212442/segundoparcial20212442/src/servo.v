module servo(
input clk,
input clave_bien,
output reg servo_pwm
);


//configuracion de servo motor
// Parámetros para tiempos en ciclos (clk=50MHz)

    parameter PERIOD = 1_000_000;    // 20 ms
    parameter PULSE_0 = 50_000;      // 1 ms (0 grados)
    parameter PULSE_90 = 75_000;     // 1.5 ms (90 grados)

    reg [19:0] counter = 0;
    reg [19:0] pulse_width = PULSE_0;

    reg open = 0;  // 0 = 0 grados, 1 = 90 grados

 // Asignar ancho de pulso según posición
    always @(*) begin
        if (open == 0)
            pulse_width = PULSE_0;
        else
            pulse_width = PULSE_90;
    end

    always @(*)begin
     if(clave_bien == 1'd1) 
     open = 1;
     else
     open = 0; 
    end

    always @(posedge clk) begin
        if (counter < PERIOD - 1)
            counter <= counter + 1;
        else
            counter <= 0;
    end

   
    always @(posedge clk) begin
        if (counter < pulse_width)
            servo_pwm <= 1;
        else
            servo_pwm <= 0;
    end

endmodule