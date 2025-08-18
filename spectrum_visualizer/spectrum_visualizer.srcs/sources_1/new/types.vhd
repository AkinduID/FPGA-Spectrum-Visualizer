----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: types - pkg
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Define reusable types
package SAMPLE_BUFFER_PKG is
    subtype BYTE_TYPE is unsigned(7 downto 0);
    type SAMPLE_BUFFER_TYPE is array (255 downto 0) of BYTE_TYPE;
end package;

package body SAMPLE_BUFFER_PKG is
end package body;
