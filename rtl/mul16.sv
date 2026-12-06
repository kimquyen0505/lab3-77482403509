`timescale 1ns/1ps
// =============================================================
// Bo nhan W x W bit, giao tiep valid/ready. Dac ta: doc/dac-ta.md
//
// Lab 3        : phan khai bao cong co loi. Sua khi cong cu bao loi
//                va doi chieu voi bang cong trong dac ta.
// Lab bo nhan  : khai bao trang thai, thanh ghi va viet than module.
// =============================================================
module mul16 #(
    parameter int W = 16
) (
    input  logic            clk,
    input  logic            rst,
    // phia yeu cau
    input  logic            req_valid,
    output logic             req_ready,
    input  logic  [W-1:0]     a,
    input  logic  [W-1:0]   b,
    // phia ket qua
    output logic             resp_valid,
    input  logic            resp_ready,
    output logic   [2*W-1:0]   p
);
    localparam int CW   = (W > 1) ? $clog2(W) : 1;   // so bit cua cnt
    localparam int LAST = W - 1;                    // gia tri cnt o vong 
    typedef enum logic [1:0] {IDLE, CALC, DONE} state_t;
    state_t state, state_next;

    logic [2*W-1:0] acc;       // tong tich luy
    logic [2*W-1:0] mcand;    // so nhan dich trai
    logic [W-1: 0]  mplier;      // so nhan dich phai
    logic [CW-1:0] cnt;         // bo dem chu ky

    // ---------- Bo dieu khien ----------
    always_ff @(posedge clk) begin
        if (rst) state <= IDLE;
        else     
            state <= state_next;
    end
    // logic chuyen trang thai
    always_comb begin
        state_next = state;               
        case (state)
            IDLE: begin
                if (req_valid) begin
                    state_next = CALC;
                end
           end

           CALC: begin 
                if (cnt == LAST[CW-1:0]) begin
                    state_next = DONE;
                end
           end

           DONE: begin
               if (resp_ready) begin
                   state_next = IDLE;
               end
           end

           default: begin
               state_next = IDLE;
           end
        endcase
    end 

    // Data path 
    always_ff @(posedge clk) begin 
        if( state == IDLE && req_valid) begin 
            acc  <= '0;
            mcand  <= {{W{1'b0}},a};
            mplier  <=b;
            cnt  <='0;
        end else if (state == CALC) begin
            if ( mplier[0] ) begin 
               acc <= acc + mcand;
            end 

           mcand  <= mcand << 1;
           mplier <= mplier >> 1;
           cnt  <= cnt + 1'b1;
        end
    end
            
       
    assign req_ready  = (state == IDLE);
    assign resp_valid = (state == DONE);
    assign p       = acc;
endmodule
