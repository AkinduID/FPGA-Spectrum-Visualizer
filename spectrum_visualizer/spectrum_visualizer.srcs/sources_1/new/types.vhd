----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: types - pkg
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

--------------------------SAMPLE_BUFFER-------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

package SAMPLE_BUFFER_PKG is
    subtype UNSIGNED_BYTE_TYPE is UNSIGNED(7 DOWNTO 0);
    type SAMPLE_BUFFER_TYPE is ARRAY (255 DOWNTO 0) of UNSIGNED_BYTE_TYPE;
end package;

package body SAMPLE_BUFFER_PKG is
end package body;

--------------------------TWIDDLE_ARRAY-------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

package TWIDDLE_ARRAY_PKG is
    subtype SIGNED_BYTE_TYPE is SIGNED(7 DOWNTO 0); 
    type TWIDDLE_ARRAY is ARRAY (0 TO 127) of SIGNED_BYTE_TYPE;
end package;

package body TWIDDLE_ARRAY_PKG is
end package body;