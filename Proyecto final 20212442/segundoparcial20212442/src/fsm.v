module safe_fsm (
    input clk_out,
    input check,
    input correct,
    input timer_done,
    input close,
    input rst,
    input force_lock,
    output reg [2:0] state
);

// Estados
parameter IDLE   = 3'b000;
parameter CHECK  = 3'b001;
parameter ERROR  = 3'b010;
parameter OPEN   = 3'b011;
parameter LOCKED = 3'b100;

// Estado actual
reg [2:0] current_state = IDLE;
reg [2:0] next_state;

// Registro de estado
always @(posedge clk_out) begin
    current_state <= next_state;
end

// Transiciones
always @(*) begin
    case (current_state)

        IDLE: begin
            if (check)
                next_state = CHECK;
            else
                next_state = IDLE;
        end

        CHECK: begin
            if (correct)
                next_state = OPEN;
            else if (force_lock)
                next_state = LOCKED;
            else
                next_state = ERROR;
        end

        ERROR: begin
            if (timer_done)
                next_state = IDLE;
            else
                next_state = ERROR;
        end

        OPEN: begin
            if (close)
                next_state = IDLE;
            else if (force_lock)
                next_state = LOCKED;
            else
                next_state = OPEN;
        end

        LOCKED: begin
            if(rst)
               next_state = IDLE;
            else
               next_state = LOCKED; // se queda aquí
            
        end

        default: next_state = IDLE;

    endcase
end

// Salida
always @(*) begin
    state = current_state;
end

endmodule