----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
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
    subtype SIGNED_BYTE_TYPE is SIGNED(7 DOWNTO 0); 
    type TWIDDLE_ARRAY is ARRAY (0 TO 127) of SIGNED_BYTE_TYPE;
    
    subtype BUFFER_DATA_TYPE is SIGNED(15 DOWNTO 0); 
    type DATA_BUFFER_ARRAY is ARRAY (0 TO 255) of BUFFER_DATA_TYPE;
    
    subtype FREQUENCY_DATA_TYPE is UNSIGNED(7 DOWNTO 0); 
    type FREQUENCY_DATA_ARRAY is ARRAY (0 TO 127) of FREQUENCY_DATA_TYPE;
    
    subtype ADDRESS_DATA_TYPE is UNSIGNED(7 DOWNTO 0); 
    type ADDRESS_DATA_ARRAY is ARRAY (0 TO 15) of ADDRESS_DATA_TYPE;
    
    subtype BUTTERFLY_OPERATOR_TWIDDLE_DATA_TYPE is SIGNED(7 DOWNTO 0);
    type BUTTERFLY_INPUT_TWIDDLE_DATA_TYPE is ARRAY (0 to 15) of BUTTERFLY_OPERATOR_TWIDDLE_DATA_TYPE;

    subtype BUTTERFLY_OPERATOR_DATA_TYPE is SIGNED(15 DOWNTO 0);
    type BUTTERFLY_INPUT_DATA_TYPE is ARRAY (0 to 15) of BUTTERFLY_OPERATOR_DATA_TYPE;
        
    subtype BUTTERFLY_OPERATOR_OUT_DATA_TYPE is SIGNED(15 DOWNTO 0);
    type BUTTERFLY_OUTPUT_DATA_TYPE is ARRAY (0 to 15) of BUTTERFLY_OPERATOR_OUT_DATA_TYPE;
        
    subtype TWIDDLE_INDEX_DATA_TYPE is UNSIGNED(6 DOWNTO 0);
    type TWIDDLE_INDEX_DATA_ARRAY_TYPE is ARRAY (0 to 15) of TWIDDLE_INDEX_DATA_TYPE;
        
    subtype TEMP_REVERSE_DATA_TYPE is SIGNED(15 DOWNTO 0);
    type TEMP_REVERSE_DATA_ARRAY_TYPE is ARRAY (0 to 15) of TEMP_REVERSE_DATA_TYPE;
        
    type TEMP_INDEX_DATA_ARRAY_TYPE is ARRAY (0 to 15) of INTEGER RANGE 0 TO 127;
    
    subtype MAGNITUDE_INPUT_DATA_TYPE is SIGNED(15 DOWNTO 0);
    type MAGNITUDE_INPUT_DATA_ARRAY_TYPE is ARRAY (0 to 15) of MAGNITUDE_INPUT_DATA_TYPE;
   
    subtype MAGNITUDE_OUTPUT_DATA_TYPE is UNSIGNED(7 DOWNTO 0);
    type MAGNITUDE_OUTPUT_DATA_ARRAY_TYPE is ARRAY (0 to 15) of MAGNITUDE_OUTPUT_DATA_TYPE;
     
    subtype BAND_DATA_TYPE is UNSIGNED(2 DOWNTO 0);
    type BAND_DATA_ARRAY_TYPE is ARRAY (0 to 7) of BAND_DATA_TYPE;
end package;

package body DATA_TYPES_PKG is
end package body;