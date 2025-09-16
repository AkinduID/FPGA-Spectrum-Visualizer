library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.fft_sys_pkg.ALL;

entity scaling_unit is
    Port (
        clk         : in STD_LOGIC;
        rst         : in STD_LOGIC;
        real_in     : in t_freq_array;
        imag_in     : in t_freq_array;
        valid_in    : in STD_LOGIC;
        scaled_data : out t_scaled_array;
        data_ready  : out STD_LOGIC
    );
end scaling_unit;

architecture Behavioral of scaling_unit is
    type state_type is (IDLE, PROCESSING, DONE);
    signal state : state_type := IDLE;
    signal idx : integer range 0 to 32 := 0;
    signal result_buffer : t_scaled_array;

    function get_abs(val : signed(15 downto 0)) return integer is
    begin
        if val < 0 then return to_integer(-val); else return to_integer(val); end if;
    end function;
begin
    process(clk)
        variable abs_r, abs_i, sum : integer;
        variable scaled_val : integer range 0 to 479;
    begin
        if rising_edge(clk) then
            if rst = '1' then
                state <= IDLE;
                idx <= 0;
                data_ready <= '0';
            else
                case state is
                    when IDLE =>
                        data_ready <= '0';
                        if valid_in = '1' then
                            state <= PROCESSING;
                            idx <= 0;
                        end if;
                    when PROCESSING =>
                        abs_r := get_abs(real_in(idx));
                        abs_i := get_abs(imag_in(idx));
                        sum := abs_r + abs_i;

                        scaled_val := (sum * 479) / 65536;

                        result_buffer(idx) <= scaled_val;

                        if idx = 31 then state <= DONE; else idx <= idx + 1; end if;
                    when DONE =>
                        scaled_data <= result_buffer;
                        data_ready <= '1';
                        state <= IDLE;
                end case;
            end if;
        end if;
    end process;
end Behavioral;
