----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: adc_controller - Behavioral
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.numeric_std.all;

entity adc_controller is
  Port ( 
      clk        : in  std_logic;  -- system clock
      reset      : in  std_logic; 
       
      -- Here the description for nexys got I2S for mic. not sure about this.
      i2s_bclk   : in  std_logic;  -- I²S bit clock
      i2s_lrclk  : in  std_logic;  -- I²S left/right clock
      i2s_sdata  : in  std_logic;  -- I²S serial data
      
      sample_out : out signed(15 downto 0); -- PCM sample
      valid_out  : out std_logic              -- high when new sample available
  );
end adc_controller;

architecture Behavioral of adc_controller is

begin


end Behavioral;
