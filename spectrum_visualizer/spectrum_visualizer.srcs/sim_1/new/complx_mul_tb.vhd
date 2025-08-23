----------------------------------------------------------------------------------
-- Create Date: 26/09/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: complx_mul - Simulation
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity complx_mul_tb is
end complx_mul_tb;

architecture Behavioral of complx_mul_tb is

    -- Component declaration
    component complx_mul
        port(
            b_re : in  SIGNED(15 DOWNTO 0);
            b_im : in  SIGNED(15 DOWNTO 0);
            w_re : in  SIGNED(7 DOWNTO 0);
            w_im : in  SIGNED(7 DOWNTO 0);
            bw_re : out SIGNED(15 DOWNTO 0);
            bw_im : out SIGNED(15 DOWNTO 0)
        );
    end component;

    -- Signals for testbench
    signal b_re_tb, b_im_tb : SIGNED(15 DOWNTO 0) := (others => '0');
    signal w_re_tb, w_im_tb : SIGNED(7 DOWNTO 0) := (others => '0');
    signal bw_re_tb, bw_im_tb : SIGNED(15 DOWNTO 0);

begin

    -- Instantiate DUT
    DUT: complx_mul
        port map(
            b_re => b_re_tb,
            b_im => b_im_tb,
            w_re => w_re_tb,
            w_im => w_im_tb,
            bw_re => bw_re_tb,
            bw_im => bw_im_tb
        );

    -- Stimulus process
    stim_proc: process
    begin
            
        -- Test case 1: (1+j1) * (1+j0) = 1 + j1 // w downscaledf by 128
        b_re_tb <= TO_SIGNED(1, 16);
        b_im_tb <= TO_SIGNED(1, 16);
        w_re_tb <= TO_SIGNED(127, 8);
        w_im_tb <= TO_SIGNED(0, 8);
        wait for 20 ns;

        -- Test case 2: (1+j1) * (1-j1) = 2
        w_re_tb <= TO_SIGNED(127, 8);
        w_im_tb <= TO_SIGNED(-128, 8);
        wait for 20 ns;

        -- Test case 3: (2+j3) * (0.5+j0) = 1 + j1.5
        b_re_tb <= TO_SIGNED(2, 16);
        b_im_tb <= TO_SIGNED(3, 16);
        w_re_tb <= TO_SIGNED(64, 8);
        w_im_tb <= TO_SIGNED(0, 8);
        wait for 20 ns;

        -- Test case 4: (3+j2) * (-0.5+j1) = -3.5 + j2
        b_re_tb <= TO_SIGNED(3, 16);
        b_im_tb <= TO_SIGNED(2, 16);
        w_re_tb <= TO_SIGNED(-64, 8);
        w_im_tb <= TO_SIGNED(127, 8);
        wait for 20 ns;

        -- End simulation
        wait;
    end process;

end Behavioral;
