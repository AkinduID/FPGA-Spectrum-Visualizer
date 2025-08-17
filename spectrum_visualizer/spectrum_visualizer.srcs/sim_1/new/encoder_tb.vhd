----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: encoder - Simulation
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity encoder_tb is
end encoder_tb;

architecture Behavioral of encoder_tb is

    -- Component declaration
    component encoder
        port(
            d_in: in integer;
            d_out: out std_logic_vector(2 downto 0)
        );
    end component;

    -- Signals for testbench
    signal d_in_tb : integer;
    signal d_out_tb : std_logic_vector(2 downto 0);

begin

    -- Instantiate DUT
    DUT: encoder
        port map(
            d_in => d_in_tb,
            d_out => d_out_tb
        );

    -- Stimulus process
    stim_proc: process
    begin
                
        -- Test case 1: 7
        d_in_tb <= 7;
        wait for 20 ns;

        -- Test case 2: 6
        d_in_tb <= 6;
        wait for 20 ns;

        -- Test case 3: 5
        d_in_tb <= 5;
        wait for 20 ns;

        -- Test case 4: 4
        d_in_tb <= 4;
        wait for 20 ns;
        
        -- Test case 5: 3
        d_in_tb <= 3;
        wait for 20 ns;

        -- Test case 6: 2
        d_in_tb <= 2;
        wait for 20 ns;

        -- Test case 7: 1
        d_in_tb <= 1;
        wait for 20 ns;

        -- Test case 8: 0
        d_in_tb <= 0;
        wait for 20 ns;

        -- End simulation
        wait;
    end process;

end Behavioral;
