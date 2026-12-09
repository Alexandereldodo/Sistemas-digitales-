module screen(
    input clk_out,
    input clk_1hz,
    input [4:0] key,
    input keypad_pressed,
    input [2:0] state,
    output reg check,
    output reg correct,
    output reg timer_done,
    output reg close,
    output reg rst,
    output reg force_lock,
    output reg clave_bien = 1'd0,
    output reg clave_mal  = 1'd0,
    output reg [31:0] disp
);

parameter IDLE   = 3'b000;
parameter CHECK  = 3'b001;
parameter ERROR  = 3'b010;
parameter OPEN   = 3'b011;
parameter LOCKED = 3'b100;

// Clave de cuatro dígitos: 2-4-1-6
parameter DIG_4 = 4'd2;
parameter DIG_3 = 4'd4;
parameter DIG_2 = 4'd1;
parameter DIG_1 = 4'd6;

reg [2:0] contador_incorrecto = 3'd0;
reg [4:0] count = 5'd0;
reg timer_active = 1'd0;

reg [3:0] dig3 = 4'd0;
reg [3:0] dig2 = 4'd0;
reg [3:0] dig1 = 4'd0;
reg [3:0] dig0 = 4'd0;
reg [1:0] cursor = 2'd0;
reg [3:0] punto;

reg [3:0] dig3_copia = 4'd0;
reg [3:0] dig2_copia = 4'd0;
reg [3:0] dig1_copia = 4'd0;
reg [3:0] dig0_copia = 4'd0;

localparam integer BLOQUEO_CICLOS = 16'd4000;
reg [15:0] bloqueo_cnt = 16'd0;
wire listo_para_nueva_tecla = (bloqueo_cnt == 16'd0);

function automatic [3:0] read_keypad;
    input [4:0] tecla;
    begin
        case (tecla)
            5'd0:  read_keypad = 4'd0;
            5'd1:  read_keypad = 4'd1;
            5'd2:  read_keypad = 4'd2;
            5'd3:  read_keypad = 4'd3;
            5'd4:  read_keypad = 4'd4;
            5'd5:  read_keypad = 4'd5;
            5'd6:  read_keypad = 4'd6;
            5'd7:  read_keypad = 4'd7;
            5'd8:  read_keypad = 4'd8;
            5'd9:  read_keypad = 4'd9;
            5'd10: read_keypad = 4'd0;
            default: read_keypad = 4'd0;
        endcase
    end
endfunction

function automatic [6:0] bcd_to_7seg;
    input [3:0] digit;
    begin
        case (digit)
            4'd0: bcd_to_7seg = 7'b0111111;
            4'd1: bcd_to_7seg = 7'b0000110;
            4'd2: bcd_to_7seg = 7'b1011011;
            4'd3: bcd_to_7seg = 7'b1001111;
            4'd4: bcd_to_7seg = 7'b1100110;
            4'd5: bcd_to_7seg = 7'b1101101;
            4'd6: bcd_to_7seg = 7'b1111101;
            4'd7: bcd_to_7seg = 7'b0000111;
            4'd8: bcd_to_7seg = 7'b1111111;
            4'd9: bcd_to_7seg = 7'b1101111;
            default: bcd_to_7seg = 7'b0000000;
        endcase
    end
endfunction

always @* begin
    punto = 4'b0000;
    punto[cursor] = 1'b1;
end

always @* begin
    disp = 32'd0;

    // Cuatro bytes, cada uno con {7 segmentos, punto decimal}.
    disp[31:24] = {bcd_to_7seg(dig3), punto[3]};
    disp[23:16] = {bcd_to_7seg(dig2), punto[2]};
    disp[15:8]  = {bcd_to_7seg(dig1), punto[1]};
    disp[7:0]   = {bcd_to_7seg(dig0), punto[0]};

    if (state == OPEN) begin
        disp[31:24] = 8'b01111110; // O
        disp[23:16] = 8'b11100110; // P
        disp[15:8]  = 8'b11110010; // E
        disp[7:0]   = 8'b10101000; // N
    end

    if (state == ERROR) begin
        if (contador_incorrecto < 3) begin
            disp[31:24] = {bcd_to_7seg(contador_incorrecto), 1'b0};
            disp[23:16] = 8'b11110010; // E
            disp[15:8]  = 8'b10100000; // r
            disp[7:0]   = 8'b10100000; // r
        end else begin
            disp[31:24] = {bcd_to_7seg(contador_incorrecto), 1'b0};
            disp[23:16] = 8'b00000000;
            disp[15:8]  = {bcd_to_7seg(count / 10), 1'b0};
            disp[7:0]   = {bcd_to_7seg(count % 10), 1'b0};
        end
    end

    if (state == LOCKED) begin
        // Contador de intentos fallidos y estado locked
        disp[31:24] = {bcd_to_7seg(contador_incorrecto), 1'b0};
        disp[23:16] = 8'b01110000; // L
        disp[15:8]  = 8'b10110000; // C
        disp[7:0]   = 8'b11100000; // K
    end
end

always @(posedge clk_out) begin
    if (state == IDLE) begin
        check <= 1'd0;
        rst <= 1'd0;
        clave_bien <= 1'd0;
        clave_mal <= 1'd0;
    end

    if (state == ERROR) begin
        dig3 <= 4'd0;
        dig2 <= 4'd0;
        dig1 <= 4'd0;
        dig0 <= 4'd0;
        cursor <= 2'd0;
        clave_mal <= 1'd1;
    end

    if (state == OPEN)
        clave_bien <= 1'd1;

    if (state == LOCKED)
        clave_mal <= 1'd1;

    if (bloqueo_cnt != 16'd0)
        bloqueo_cnt <= bloqueo_cnt - 16'd1;

    if (keypad_pressed && listo_para_nueva_tecla) begin
        bloqueo_cnt <= BLOQUEO_CICLOS;

        if (state == IDLE) begin
            close <= 1'd0;
            check <= 1'd0;
            clave_bien <= 1'd0;
            clave_mal <= 1'd0;
            rst <= 1'd0;

            case (key)
                5'd11: begin // A: cursor a la izquierda
                    if (cursor > 2'd0)
                        cursor <= cursor - 2'd1;
                end

                5'd12: begin // B: cursor a la derecha
                    if (cursor < 2'd3)
                        cursor <= cursor + 2'd1;
                end

                5'd13: begin // C: borrar entrada
                    dig3 <= 4'd0;
                    dig2 <= 4'd0;
                    dig1 <= 4'd0;
                    dig0 <= 4'd0;
                    cursor <= 2'd0;
                end

                5'd14: begin // D: Enter; copiar y solicitar validación
                    dig3_copia <= dig3;
                    dig2_copia <= dig2;
                    dig1_copia <= dig1;
                    dig0_copia <= dig0;
                    cursor <= 2'd0;
                    check <= 1'd1;
                end

                5'd16: rst <= 1'd1;

                5'd0, 5'd1, 5'd2, 5'd3, 5'd4,
                5'd5, 5'd6, 5'd7, 5'd8, 5'd9, 5'd10: begin
                    case (cursor)
                        2'd0: dig3 <= read_keypad(key);
                        2'd1: dig2 <= read_keypad(key);
                        2'd2: dig1 <= read_keypad(key);
                        2'd3: dig0 <= read_keypad(key);
                    endcase

                    if (cursor < 2'd3)
                        cursor <= cursor + 2'd1;
                end

                default: ;
            endcase
        end

        if (state == OPEN) begin
            clave_bien <= 1'd1;

            if (key == 5'd15) begin // cerrar
                close <= 1'd1;
                dig3 <= 4'd0;
                dig2 <= 4'd0;
                dig1 <= 4'd0;
                dig0 <= 4'd0;
                cursor <= 2'd0;
            end
        end

        if (state == ERROR) begin
            dig3 <= 4'd0;
            dig2 <= 4'd0;
            dig1 <= 4'd0;
            dig0 <= 4'd0;
            cursor <= 2'd0;
            clave_mal <= 1'd1;
        end

        if (state == LOCKED) begin
            clave_mal <= 1'd1;
            dig3 <= 4'd0;
            dig2 <= 4'd0;
            dig1 <= 4'd0;
            dig0 <= 4'd0;
            cursor <= 2'd0;

            if (key == 5'd16)
                rst <= 1'd1;
        end
    end
end

always @(*) begin
    correct = 1'd0;

    if (state == CHECK) begin
        if ((DIG_4 == dig3_copia) &&
            (DIG_3 == dig2_copia) &&
            (DIG_2 == dig1_copia) &&
            (DIG_1 == dig0_copia))
            correct = 1'd1;
    end
end

always @(posedge clk_out) begin
    if (state == CHECK) begin
        if (correct)
            contador_incorrecto <= 3'd0;
        else
            contador_incorrecto <= contador_incorrecto + 3'd1;
    end
end

always @(posedge clk_1hz) begin
    if (state == ERROR && count == 1)
        timer_done <= 1'd1;
    else
        timer_done <= 1'd0;
end

always @(*) begin
    force_lock = 1'd0;

    if (state == CHECK && contador_incorrecto >= 3'd5 && !correct)
        force_lock = 1'd1;
end

always @(posedge clk_1hz) begin
    if (state == ERROR) begin
        if (!timer_active) begin
            timer_active <= 1'd1;

            if (contador_incorrecto == 3)
                count <= 5'd3;
            else if (contador_incorrecto == 4)
                count <= 5'd6;
            else if (contador_incorrecto == 5)
                count <= 5'd12;
            else if (contador_incorrecto < 3)
                count <= 5'd2;
        end else if (count > 0) begin
            count <= count - 1'b1;
        end
    end else begin
        timer_active <= 1'd0;
        count <= 5'd0;
    end
end

endmodule
