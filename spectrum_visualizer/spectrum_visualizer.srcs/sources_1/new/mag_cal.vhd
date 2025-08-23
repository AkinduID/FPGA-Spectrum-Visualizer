----------------------------------------------------------------------------------
-- Create Date: 26/09/2025 12:11:50 PM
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
        x_re, x_im : IN  SIGNED(15 DOWNTO 0);
        mag        : OUT UNSIGNED(15 DOWNTO 0)
    );
end mag_cal;

architecture Behavioral of mag_cal is

begin
    process(x_re, x_im)
        variable max_val, min_val : SIGNED(15 DOWNTO 0);
        variable temp, temp_var   : UNSIGNED(31 DOWNTO 0);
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
        temp_var := RESIZE(UNSIGNED(max_val), 16) * 96 +
                    RESIZE(UNSIGNED(min_val), 16) * 40;
        
        if temp_var MOD 100 >= 80 then
            temp := (temp_var / 100) + 1;
        else
            temp := (temp_var / 100);
        end if;
        
        mag <= RESIZE(temp, 16);           -- temp is already unsigned

    end process;
end Behavioral;
