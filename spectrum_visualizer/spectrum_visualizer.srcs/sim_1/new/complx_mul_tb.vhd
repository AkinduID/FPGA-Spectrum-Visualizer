----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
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
            a_re : in  SIGNED(15 DOWNTO 0);
            a_im : in  SIGNED(15 DOWNTO 0);
            b_re : in  SIGNED(7 DOWNTO 0);
            b_im : in  SIGNED(7 DOWNTO 0);
            y_re : out SIGNED(15 DOWNTO 0);
            y_im : out SIGNED(15 DOWNTO 0)
        );
    end component;

    -- Signals for testbench
    signal a_re_tb, a_im_tb : SIGNED(15 DOWNTO 0) := (others => '0');
    signal b_re_tb, b_im_tb : SIGNED(7 DOWNTO 0) := (others => '0');
    signal y_re_tb, y_im_tb : SIGNED(15 DOWNTO 0);

begin

    -- Instantiate DUT
    DUT: complx_mul
        port map(
            a_re => a_re_tb,
            a_im => a_im_tb,
            b_re => b_re_tb,
            b_im => b_im_tb,
            y_re => y_re_tb,
            y_im => y_im_tb
        );

    -- Stimulus process
    stim_proc: process
    begin
            
        -- Test case 1: (1+j1) * (1+j0) = 1 + j1
        a_re_tb <= TO_SIGNED(1, 16);
        a_im_tb <= TO_SIGNED(1, 16);
        b_re_tb <= TO_SIGNED(1, 8);
        b_im_tb <= TO_SIGNED(0, 8);
        wait for 20 ns;

        -- Test case 2: (1+j1) * (1-j1) = 2
        b_re_tb <= TO_SIGNED(1, 8);
        b_im_tb <= TO_SIGNED(-1, 8);
        wait for 20 ns;

        -- Test case 3: (2+j3) * (4+j0) = 8 + j12
        a_re_tb <= TO_SIGNED(2, 16);
        a_im_tb <= TO_SIGNED(3, 16);
        b_re_tb <= TO_SIGNED(4, 8);
        b_im_tb <= TO_SIGNED(0, 8);
        wait for 20 ns;

        -- Test case 4: (3+j2) * (1+j1) = 1 + j5
        a_re_tb <= TO_SIGNED(3, 16);
        a_im_tb <= TO_SIGNED(2, 16);
        b_re_tb <= TO_SIGNED(1, 8);
        b_im_tb <= TO_SIGNED(1, 8);
        wait for 20 ns;

        -- End simulation
        wait;
    end process;

end Behavioral;
