
module vga_sram_controller (
    input  logic        clk_25mhz,   
    input  logic        rst_n,      
    
    output logic        hsync,     
    output logic        vsync,     
    output logic [2:0]  vga_r,      
    output logic [2:0]  vga_g,       
    output logic [1:0]  vga_b,      
    
    output logic [18:0] sram_addr,   
    input  logic [7:0]  sram_rdata,  
    output logic        sram_ce_n,   
    output logic        sram_oe_n    
);

    localparam int H_ACTIVE      = 640;
    localparam int H_FRONT_PORCH = 16;
    localparam int H_SYNC_PULSE  = 96;
    localparam int H_BACK_PORCH  = 48;

    localparam int V_ACTIVE      = 480;
    localparam int V_FRONT_PORCH = 10;
    localparam int V_SYNC_PULSE  = 2;
    localparam int V_BACK_PORCH  = 33;

    typedef enum logic [1:0] {
        ST_VISIBLE     = 2'b00,
        ST_FRONT_PORCH = 2'b01,
        ST_SYNC_PULSE  = 2'b10,
        ST_BACK_PORCH  = 2'b11
    } vga_state_e;

    vga_state_e h_state, h_next;
    vga_state_e v_state, v_next;

    logic [9:0] h_count, h_count_next;
    logic [9:0] v_count, v_count_next;

    logic video_on;
    logic end_of_line;

    assign end_of_line = (h_state == ST_BACK_PORCH) && (h_count == (H_BACK_PORCH - 1));

    always_ff @(posedge clk_25mhz or negedge rst_n) begin
        if (!rst_n) begin
            h_state <= ST_VISIBLE;
            v_state <= ST_VISIBLE;
            h_count <= '0;
            v_count <= '0;
        end else begin
            h_state <= h_next;
            v_state <= v_next;
            h_count <= h_count_next;
            v_count <= v_count_next;
        end
    end

    always_comb begin
        h_next       = h_state;
        h_count_next = h_count + 1'b1;

        case (h_state)
            ST_VISIBLE: begin
                if (h_count == (H_ACTIVE - 1)) begin
                    h_next       = ST_FRONT_PORCH;
                    h_count_next = '0;
                end
            end
            ST_FRONT_PORCH: begin
                if (h_count == (H_FRONT_PORCH - 1)) begin
                    h_next       = ST_SYNC_PULSE;
                    h_count_next = '0;
                end
            end
            ST_SYNC_PULSE: begin
                if (h_count == (H_SYNC_PULSE - 1)) begin
                    h_next       = ST_BACK_PORCH;
                    h_count_next = '0;
                end
            end
            ST_BACK_PORCH: begin
                if (h_count == (H_BACK_PORCH - 1)) begin
                    h_next       = ST_VISIBLE;
                    h_count_next = '0;
                end
            end
            default: h_next = ST_VISIBLE;
        endcase
    end

    always_comb begin
        v_next       = v_state;
        v_count_next = v_count;

        if (end_of_line) begin
            v_count_next = v_count + 1'b1;

            case (v_state)
                ST_VISIBLE: begin
                    if (v_count == (V_ACTIVE - 1)) begin
                        v_next       = ST_FRONT_PORCH;
                        v_count_next = '0;
                    end
                end
                ST_FRONT_PORCH: begin
                    if (v_count == (V_FRONT_PORCH - 1)) begin
                        v_next       = ST_SYNC_PULSE;
                        v_count_next = '0;
                    end
                end
                ST_SYNC_PULSE: begin
                    if (v_count == (V_SYNC_PULSE - 1)) begin
                        v_next       = ST_BACK_PORCH;
                        v_count_next = '0;
                    end
                end
                ST_BACK_PORCH: begin
                    if (v_count == (V_BACK_PORCH - 1)) begin
                        v_next       = ST_VISIBLE;
                        v_count_next = '0;
                    end
                end
                default: v_next = ST_VISIBLE;
            endcase
        end
    end

    assign hsync    = (h_state == ST_SYNC_PULSE) ? 1'b0 : 1'b1;
    assign vsync    = (v_state == ST_SYNC_PULSE) ? 1'b0 : 1'b1;
    assign video_on = (h_state == ST_VISIBLE) && (v_state == ST_VISIBLE);

    assign sram_ce_n = 1'b0;
    assign sram_oe_n = 1'b0;

    assign sram_addr = video_on ? ((v_count * H_ACTIVE) + h_count) : 19'd0;

    assign vga_r = video_on ? sram_rdata[7:5] : 3'b000;
    assign vga_g = video_on ? sram_rdata[4:2] : 3'b000;
    assign vga_b = video_on ? sram_rdata[1:0] : 2'b00;

endmodule
