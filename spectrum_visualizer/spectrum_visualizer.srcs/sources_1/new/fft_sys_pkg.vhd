library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

package fft_sys_pkg is
    -- 32 bins (Nyquist of 64-point FFT), signed 16-bit for internal processing
    type t_freq_array is array (0 to 31) of signed(15 downto 0);
    
    -- 32 bins, scaled integer 0 to 399 for display
    type t_scaled_array is array (0 to 31) of integer range 0 to 479;
end package fft_sys_pkg;