----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: mag_cal - Behavioral
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity mag_cal is
    port(
        x_re, x_im : IN  SIGNED(7 DOWNTO 0);
        mag        : OUT UNSIGNED(7 DOWNTO 0)
    );
end mag_cal;

architecture Behavioral of mag_cal is

begin
    process(x_re, x_im)
        variable max_val, min_val : SIGNED(7 DOWNTO 0);
        variable temp, temp_var   : UNSIGNED(15 DOWNTO 0);
    begin
        -- find max and min
        if ABS(x_re) > ABS(x_im) then
            max_val := ABS(x_re);
            min_val := ABS(x_im);
        else
            max_val := ABS(x_im);
            min_val := ABS(x_re);
        end if;

        -- compute (96*max + 40*min)/100
        temp_var := RESIZE(UNSIGNED(max_val), 8) * 96 +
                    RESIZE(UNSIGNED(min_val), 8) * 40;

        temp := temp_var / 100;
    
        if temp >= 255 then
            mag <= TO_UNSIGNED(255, 8);       -- directly make 8-bit unsigned
        else
            mag <= RESIZE(temp, 8);           -- temp is already unsigned
        end if;

    end process;
end Behavioral;
