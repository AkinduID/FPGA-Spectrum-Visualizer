----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: band_scaler - Behavioral
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity band_scaler is
  Port ( 
        d_in : in unsigned(15 downto 0);
        d_out: out unsigned(2 downto 0)
  );
end band_scaler;

architecture Behavioral of band_scaler is

begin
    d_out <= d_in(15 downto 13);

end Behavioral;
