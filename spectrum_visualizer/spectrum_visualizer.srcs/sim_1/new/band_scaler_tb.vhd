----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: band_scaler - Simulation
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity band_scaler_tb is
end band_scaler_tb;

architecture Behavioral of band_scaler_tb is
    
    component band_scaler
        Port (
            d_in  : in  unsigned(15 downto 0);
            d_out : out unsigned(2 downto 0)
        );
    end component;
    
    signal d_in_tb  : unsigned(15 downto 0) := (others => '0');
    signal d_out_tb : unsigned(2 downto 0);
    
begin
    -- Instantiate DUT
    uut: band_scaler
        port map(
            d_in  => d_in_tb,
            d_out => d_out_tb
        );
    
    -- Stimulus Process
    stim_proc: process
    begin
        -- Band 0 -> expect d_out = 000
        d_in_tb <= to_unsigned(0, 16);
        wait for 10 ns;
    
        -- Band 1 -> expect d_out = 001
        d_in_tb <= to_unsigned(9000, 16);
        wait for 10 ns;
    
        -- Band 2 -> expect d_out = 010
        d_in_tb <= to_unsigned(17000, 16);
        wait for 10 ns;
    
        -- Band 3 -> expect d_out = 011
        d_in_tb <= to_unsigned(25000, 16);
        wait for 10 ns;
    
        -- Band 4 -> expect d_out = 100
        d_in_tb <= to_unsigned(33000, 16);
        wait for 10 ns;
    
        -- Band 5 -> expect d_out = 101
        d_in_tb <= to_unsigned(42000, 16);
        wait for 10 ns;
    
        -- Band 6 -> expect d_out = 110
        d_in_tb <= to_unsigned(50000, 16);
        wait for 10 ns;
    
        -- Band 7 -> expect d_out = 111
        d_in_tb <= to_unsigned(60000, 16);
        wait for 10 ns;
    
        wait; -- stop simulation
    end process;
end Behavioral;
