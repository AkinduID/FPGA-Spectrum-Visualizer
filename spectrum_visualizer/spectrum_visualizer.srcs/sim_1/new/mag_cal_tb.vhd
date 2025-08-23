----------------------------------------------------------------------------------
-- Create Date: 26/09/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: mag_cal - Simulation
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity mag_cal_tb is
end mag_cal_tb;

architecture Behavioral of mag_cal_tb is

    -- Component declaration
    component mag_cal
        port(
            x_re : IN  SIGNED(15 DOWNTO 0);
            x_im : IN  SIGNED(15 DOWNTO 0);
            mag : OUT UNSIGNED(15 DOWNTO 0)
        );
    end component;

    -- Signals for testbench
    signal x_re_tb, x_im_tb : SIGNED(15 DOWNTO 0) := (others => '0');
    signal mag_tb : UNSIGNED(15 DOWNTO 0) := (others => '0');

begin

    -- Instantiate DUT
    DUT: mag_cal
        port map(
            x_re => x_re_tb,
            x_im => x_im_tb,
            mag => mag_tb
        );

    -- Stimulus process
    stim_proc: process
    begin
                
        -- Test case 1: |(3+j4)|  = 5.04
        x_re_tb <= TO_SIGNED(3, 16);
        x_im_tb <= TO_SIGNED(4, 16);
        wait for 20 ns;

        -- Test case 2: |(-8 + j8)| = 10.72 
        x_re_tb <= TO_SIGNED(-8, 16);
        x_im_tb <= TO_SIGNED(8, 16);
        wait for 20 ns;

        -- Test case 3: |(5 + j-12)| = 13.28
        x_re_tb <= TO_SIGNED(5, 16);
        x_im_tb <= TO_SIGNED(-12, 16);
        wait for 20 ns;

        -- Test case 4: |(3 + j2)| = 3.62
        x_re_tb <= TO_SIGNED(3, 16);
        x_im_tb <= TO_SIGNED(2, 16);
        wait for 20 ns;
        
        -- Test case 5: |(100 + j240)| = 265.6
        x_re_tb <= TO_SIGNED(100, 16);
        x_im_tb <= TO_SIGNED(127, 16);
        wait for 20 ns;

        -- End simulation
        wait;
    end process;

end Behavioral;
