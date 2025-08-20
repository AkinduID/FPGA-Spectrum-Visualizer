----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: butterfly_operator - Behavioral
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity butterfly_operator is
    Port (
        clk                 : IN  STD_LOGIC;
        reset               : IN  STD_LOGIC;
        a_re, a_im          : IN  SIGNED(7 DOWNTO 0);
        b_re, b_im          : IN  SIGNED(7 DOWNTO 0);
        w_re, w_im          : IN  SIGNED(7 DOWNTO 0);
        valid_in            : IN  STD_LOGIC;
        a_out_re, a_out_im  : OUT SIGNED(15 DOWNTO 0);
        b_out_re, b_out_im  : OUT SIGNED(15 DOWNTO 0);
        valid_out           : OUT STD_LOGIC
    );
end butterfly_operator;

architecture Behavioral of butterfly_operator is
    signal bw_re, bw_im : SIGNED(15 DOWNTO 0);
begin

    COMPLX_MUL: entity work.complx_mul
        port map(
            a_re => b_re,
            a_im => b_im,
            b_re => w_re,
            b_im => w_im,
            y_re => bw_re,
            y_im => bw_im
        );
     
    process(clk)
    begin
        if reset = '1' then
            a_out_re <= (others => '0');
            a_out_im <= (others => '0');
            b_out_re <= (others => '0');
            b_out_im <= (others => '0');
            valid_out <= '0';

        elsif rising_edge(clk) then
            if valid_in = '1' then
            
                -- Butterfly outputs (truncate multiplier's 16-bit result to 8-bit)
                --  A + B . W
                a_out_re <= resize(a_re + bw_re, 16);
                a_out_im <= resize(a_im + bw_im, 16);
                
                -- A - B . W
                b_out_re <= resize(a_re - bw_re, 16);
                b_out_im <= resize(a_im - bw_im, 16);
                
                valid_out <= '1';
            else
                valid_out <= '0';
            end if;
        end if;
    end process;
end Behavioral;
