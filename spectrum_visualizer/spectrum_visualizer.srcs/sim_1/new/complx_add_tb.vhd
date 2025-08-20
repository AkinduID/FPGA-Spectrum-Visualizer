----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: complx_add - Simulation
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity complx_add_tb is
end complx_add_tb;

architecture Behavioral of complx_add_tb is

    -- Component declaration
    component complx_add
        port(
            a_re : IN  SIGNED(15 DOWNTO 0);
            a_im : IN  SIGNED(15 DOWNTO 0);
            b_re : IN  SIGNED(15 DOWNTO 0);
            b_im : IN  SIGNED(15 DOWNTO 0);
            y_re : OUT SIGNED(15 DOWNTO 0);
            y_im : OUT SIGNED(15 DOWNTO 0)
        );
    end component;

    -- Testbench signals
    signal a_re_tb, a_im_tb : SIGNED(15 DOWNTO 0) := (others => '0');
    signal b_re_tb, b_im_tb : SIGNED(15 DOWNTO 0) := (others => '0');
    signal y_re_tb, y_im_tb : SIGNED(15 DOWNTO 0);

begin

    -- Instantiate DUT
    DUT: complx_add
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
        -- Test case 1: (1+j2) + (3+j4) = 4 + j6
        a_re_tb <= TO_SIGNED(1,16);
        a_im_tb <= TO_SIGNED(2,16);
        b_re_tb <= TO_SIGNED(3,16);
        b_im_tb <= TO_SIGNED(4,16);
        wait for 20 ns;

        -- Test case 2: (-1+j1) + (2+j3) = 1 + j4
        a_re_tb <= TO_SIGNED(-1,16);
        a_im_tb <= TO_SIGNED(1,16);
        b_re_tb <= TO_SIGNED(2,16);
        b_im_tb <= TO_SIGNED(3,16);
        wait for 20 ns;

        -- Test case 3: (0+j0) + (5+j-2) = 5 + j-2
        a_re_tb <= TO_SIGNED(0,16);
        a_im_tb <= TO_SIGNED(0,16);
        b_re_tb <= TO_SIGNED(5,16);
        b_im_tb <= TO_SIGNED(-2,16);
        wait for 20 ns;

        -- Test case 4: (7+j-3) + (-2+j4) = 5 + j1
        a_re_tb <= TO_SIGNED(7,16);
        a_im_tb <= TO_SIGNED(-3,16);
        b_re_tb <= TO_SIGNED(-2,16);
        b_im_tb <= TO_SIGNED(4,16);
        wait for 20 ns;

        -- End simulation
        wait;
    end process;

end Behavioral;
