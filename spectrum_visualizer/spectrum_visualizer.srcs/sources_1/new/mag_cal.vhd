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
        x_re, x_im : in  signed(7 downto 0);
        mag        : out unsigned(7 downto 0)
    );
end mag_cal;

architecture Behavioral of mag_cal is

begin
    process(x_re, x_im)
        variable max_val, min_val : signed(7 downto 0);
        variable temp, temp_var   : unsigned(15 downto 0);
    begin
        -- find max and min
        if abs(x_re) > abs(x_im) then
            max_val := abs(x_re);
            min_val := abs(x_im);
        else
            max_val := abs(x_im);
            min_val := abs(x_re);
        end if;

        -- compute (96*max + 40*min)/100
        temp_var := resize(unsigned(max_val), 8) * 96 +
                    resize(unsigned(min_val), 8) * 40;

        temp := temp_var / 100;
    
        if temp >= 255 then
            mag <= to_unsigned(255, 8);       -- directly make 8-bit unsigned
        else
            mag <= resize(temp, 8);           -- temp is already unsigned
        end if;

    end process;
end Behavioral;
