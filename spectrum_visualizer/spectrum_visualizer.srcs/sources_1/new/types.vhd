----------------------------------------------------------------------------------
-- Create Date: 26/09/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: types - pkg
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

--------------------------DATA_TYPES-------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

package DATA_TYPES_PKG is

    subtype BUFFER_DATA_TYPE is SIGNED(15 DOWNTO 0); 
    type DATA_BUFFER_ARRAY is ARRAY (0 TO 15) of BUFFER_DATA_TYPE;
    
    subtype SIGNED_BYTE_TYPE is SIGNED(7 DOWNTO 0); 
    type TWIDDLE_ARRAY is ARRAY (0 TO 7) of SIGNED_BYTE_TYPE;
        
    subtype BAND_DATA_TYPE is UNSIGNED(2 DOWNTO 0);
    type BAND_DATA_ARRAY_TYPE is ARRAY (0 to 7) of BAND_DATA_TYPE;

    subtype FREQUENCY_DATA_TYPE is UNSIGNED(15 DOWNTO 0); 
    type FREQUENCY_DATA_ARRAY is ARRAY (0 TO 7) of FREQUENCY_DATA_TYPE;     
    
end package;

package body DATA_TYPES_PKG is
end package body;