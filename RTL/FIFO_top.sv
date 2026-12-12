module FIFO_top();

bit clk;

initial begin
    clk = 0;
    forever begin
        #2 clk = ~clk;
    end
end

FIFO_if v_if (clk);
FIFO DUT (v_if);
FIFO_tb TB (v_if);
FIFO_mon mon (v_if);

always_comb begin
    if(!v_if.rst_n)begin
        a_reset : assert final(DUT.wr_ptr == 0 && DUT.rd_ptr == 0 && DUT.count == 0);
    end
end
endmodule