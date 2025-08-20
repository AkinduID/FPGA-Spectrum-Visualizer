----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: butterfly_operator - Simulation
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity butterfly_operator_tb is
end butterfly_operator_tb;

architecture Behavioral of butterfly_operator_tb is
    component butterfly_operator
        port(
            a_re, a_im          : IN  SIGNED(15 DOWNTO 0);
            b_re, b_im          : IN  SIGNED(15 DOWNTO 0);
            w_re, w_im          : IN  SIGNED(15 DOWNTO 0);
            valid_in            : IN  STD_LOGIC;
            a_out_re, a_out_im  : OUT SIGNED(15 DOWNTO 0);
            b_out_re, b_out_im  : OUT SIGNED(15 DOWNTO 0);
            valid_out           : OUT STD_LOGIC
        );
    end component;
    
    signal  valid_in_tb, valid_out_tb : STD_LOGIC;
    signal a_re_tb, b_re_tb, w_re_tb : SIGNED(15 DOWNTO 0);
    signal a_im_tb, b_im_tb, w_im_tb : SIGNED(15 DOWNTO 0);
    signal a_out_re_tb, b_out_re_tb, a_out_im_tb, b_out_im_tb : SIGNED(15 DOWNTO 0);

    constant clk_period : TIME := 10 ns;
begin
    DUT: butterfly_operator
        port map(
            a_re => a_re_tb,
            a_im => a_im_tb,
            b_re => b_re_tb,     
            b_im => b_im_tb,
            w_re => w_re_tb,
            w_im => w_im_tb,
            valid_in => valid_in_tb,
            valid_out => valid_out_tb,
            a_out_re => a_out_re_tb,
            a_out_im => a_out_im_tb,
            b_out_re => b_out_re_tb,
            b_out_im => b_out_im_tb
        );
    
    simulation: process
    begin
         valid_in_tb <= '0';
         wait for clk_period;
    
         -- a = (3 + j2), b = (1 + j-1), w = (1 + j0)
         -- Expected: a_out : 4 + j1, b_out: 2 + j3
         a_re_tb <= TO_SIGNED(3, 16);
         a_im_tb <= TO_SIGNED(2, 16);
         b_re_tb <= TO_SIGNED(1, 16);
         b_im_tb <= TO_SIGNED(-1, 16);
         w_re_tb <= TO_SIGNED(1, 16);
         w_im_tb <= TO_SIGNED(0, 16);
         valid_in_tb <= '1';
         wait for clk_period;
         valid_in_tb <= '0';
         wait for 3*clk_period;
    
         -- a = (4 + j0), b = (2 + j1), w = (0 + j-1)
         -- Expected: a_out : 5 + j-2, b_out: 3 + j2
         a_re_tb <= TO_SIGNED(4, 16);
         a_im_tb <= TO_SIGNED(0, 16);
         b_re_tb <= TO_SIGNED(2, 16);
         b_im_tb <= TO_SIGNED(1, 16);
         w_re_tb <= TO_SIGNED(0, 16);
         w_im_tb <= TO_SIGNED(-1, 16);
         valid_in_tb <= '1';
         wait for clk_period;
         valid_in_tb <= '0';
         wait for 3*clk_period;
    
         -- a = (5 + j3), b = (1 + j2), w = (45 + j45)
         -- Expected: a_out : -40 + j138, b_out: 50 + j-132
         a_re_tb <= TO_SIGNED(5, 16);
         a_im_tb <= TO_SIGNED(3, 16);
         b_re_tb <= TO_SIGNED(1, 16);
         b_im_tb <= TO_SIGNED(2, 16);
         w_re_tb <= TO_SIGNED(45, 16);
         w_im_tb <= TO_SIGNED(45, 16);
         valid_in_tb <= '1';
         wait for clk_period;
         valid_in_tb <= '0';
         wait for 5*clk_period;
    
         -- End of simulation
         wait;
    end process;   
end Behavioral;
