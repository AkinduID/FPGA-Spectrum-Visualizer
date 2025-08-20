----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: decoder - Simulation
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity decoder_tb is
end decoder_tb;

architecture Behavioral of decoder_tb is

    component decoder
        port(
            d_in  : IN  STD_LOGIC_VECTOR(7 DOWNTO 0);
            d_out : OUT UNSIGNED(7 DOWNTO 0)
        );
    end component;
    
    signal d_in  : STD_LOGIC_VECTOR(7 DOWNTO 0) := (others => '0');
    signal d_out : UNSIGNED(7 DOWNTO 0);

begin
    -- Instantiate DUT
    uut: decoder
        port map(
            d_in  => d_in,
            d_out => d_out
        );
    
    -- Stimulus process
    stim_proc: process
    begin
        -- Test case 1
        d_in <= "00000000";  -- 0
        wait for 10 ns;
    
        -- Test case 2
        d_in <= "00001111";  -- 15
        wait for 10 ns;
    
        -- Test case 3
        d_in <= "10000000";  -- 128
        wait for 10 ns;
    
        -- Test case 4
        d_in <= "11111111";  -- 255
        wait for 10 ns;
    
        -- Test case 5
        d_in <= "01010101";  -- 85
        wait for 10 ns;
    
        wait;  -- stop simulation
    end process;
end Behavioral;
