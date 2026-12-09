module keypad (
    input        clk_out,
    input  [3:0] col,
    output reg [3:0] rows,
    output reg [4:0] key = 5'd31,   // último valor de tecla (inicialmente 31 = nada)
    output reg       keypad_pressed = 1'b0
);

    reg [1:0]  contador = 2'd0;
    reg [24:0] rebote   = 25'd0;

    localparam [24:0] DEBOUNCE_MAX = 25'd2500;

    // =========================
    // Barrido de filas
    // =========================
    always @(posedge clk_out) begin
        case (contador)
            2'd0: rows <= 4'b1000;
            2'd1: rows <= 4'b0100;
            2'd2: rows <= 4'b0010;
            2'd3: rows <= 4'b0001;
        endcase

        contador <= contador + 2'd1;
    end

    // =========================
    // Decodificación combinacional
    // =========================
    reg [4:0] key_next;
    reg       is_valid;

    always @* begin
        key_next = key;     // por defecto: mantener el último valor
        is_valid = 1'b0;    // por defecto: ninguna tecla nueva

        case (col)
            4'b1000: begin
                // columna 1 => 1,4,7,*
                case (rows)
                    4'b1000: begin key_next = 5'd1;  is_valid = 1'b1; end // 1
                    4'b0100: begin key_next = 5'd4;  is_valid = 1'b1; end // 4
                    4'b0010: begin key_next = 5'd7;  is_valid = 1'b1; end // 7
                    4'b0001: begin key_next = 5'd16; is_valid = 1'b1; end // *
                    default: ;
                endcase
            end

            4'b0100: begin
                // columna 2 => 2,5,8,0
                case (rows)
                    4'b1000: begin key_next = 5'd2;  is_valid = 1'b1; end // 2
                    4'b0100: begin key_next = 5'd5;  is_valid = 1'b1; end // 5
                    4'b0010: begin key_next = 5'd8;  is_valid = 1'b1; end // 8
                    4'b0001: begin key_next = 5'd10; is_valid = 1'b1; end // 0
                    default: ;
                endcase
            end

            4'b0010: begin
                // columna 3 => 3,6,9,#
                case (rows)
                    4'b1000: begin key_next = 5'd3;  is_valid = 1'b1; end // 3
                    4'b0100: begin key_next = 5'd6;  is_valid = 1'b1; end // 6
                    4'b0010: begin key_next = 5'd9;  is_valid = 1'b1; end // 9
                    4'b0001: begin key_next = 5'd15; is_valid = 1'b1; end // #
                    default: ;
                endcase
            end

            4'b0001: begin
                // columna 4 => A,B,C,D
                case (rows)
                    4'b1000: begin key_next = 5'd11; is_valid = 1'b1; end // A
                    4'b0100: begin key_next = 5'd12; is_valid = 1'b1; end // B
                    4'b0010: begin key_next = 5'd13; is_valid = 1'b1; end // C
                    4'b0001: begin key_next = 5'd14; is_valid = 1'b1; end // D
                    default: ;
                endcase
            end

            default: ;
        endcase
    end

    // =========================
    // Rebote + latch de tecla
    // =========================
    always @(posedge clk_out) begin
        keypad_pressed <= 1'b0;  // por defecto, sin pulso
        key  <= 5'd31;
        if (is_valid) begin
            // hay una tecla detectada en este ciclo
            if (rebote == 25'd0) begin
                // nueva pulsación: generamos pulso y actualizamos key
                key            <= key_next;
                keypad_pressed <= 1'b1;
                rebote         <= DEBOUNCE_MAX;
            end else begin
                // aún en tiempo de rebote, solo contamos
                rebote <= rebote - 25'd1;
            end
        end else begin
            // no hay tecla en este ciclo
            rebote <= 25'd0;
        end
    end

endmodule