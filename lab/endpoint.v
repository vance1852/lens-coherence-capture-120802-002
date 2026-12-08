`timescale 1ns/1ps
// 光学台架仅输出位置反馈与剩余动量，不调度马达。
module lens_endpoint_tb;
    reg clk=0, inertia=0;
    integer tick=0;
    integer command_tick, feedback_tick, quiet_until;
    integer current_position=0;
    reg [1:0] phase=0;
    always #5 clk=~clk;
    always @(posedge clk) tick<=tick+1;
    task move_feedback;
        input integer delay_ticks;
        begin
            repeat (delay_ticks) @(negedge clk);
            case(phase)
                0: phase=1;
                1: phase=3;
                3: phase=2;
                2: phase=0;
            endcase
            current_position=current_position+1;
            feedback_tick=tick;
        end
    endtask
    initial begin
        inertia=$test$plusargs("inertia");
        $dumpfile("out/endpoint.vcd"); $dumpvars(0,lens_endpoint_tb);
        repeat (8) @(negedge clk);
        command_tick=tick;
        move_feedback(inertia ? 5 : 2);
        if (inertia) move_feedback(7);
        quiet_until=feedback_tick+14;
        if (inertia && quiet_until-command_tick<=14) $finish_and_return(1);
        $display("末次驱动拍=%0d 末次反馈拍=%0d 安静窗最早截止=%0d 位移=%0d",
                  command_tick,feedback_tick,quiet_until,current_position);
        $finish;
    end
endmodule
