----------------------------------------------------------------------------------
-- Create Date: 26/09/2025 12:11:50 PM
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
        a_re, a_im          : IN  SIGNED(15 DOWNTO 0);
        b_re, b_im          : IN  SIGNED(15 DOWNTO 0);
        w_re, w_im          : IN  SIGNED(7 DOWNTO 0);
        a_out_re, a_out_im  : OUT SIGNED(15 DOWNTO 0);
        b_out_re, b_out_im  : OUT SIGNED(15 DOWNTO 0)
    );
end butterfly_operator;

architecture Behavioral of butterfly_operator is
    signal bw_re, bw_im : SIGNED(15 DOWNTO 0);
begin

    complx_mul: entity work.complx_mul
        port map(
            b_re => b_re,
            b_im => b_im,
            w_re => w_re,
            w_im => w_im,
            bw_re => bw_re,
            bw_im => bw_im
        );
     
    -- Butterfly outputs (truncate multiplier's 16-bit result to 8-bit)
    --  A + B . W
    a_out_re <= resize(a_re + bw_re, 16);
    a_out_im <= resize(a_im + bw_im, 16);
    
    -- A - B . W
    b_out_re <= resize(a_re - bw_re, 16);
    b_out_im <= resize(a_im - bw_im, 16);
        
end Behavioral;
