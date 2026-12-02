-----------------------------------------------------------------------------------
--Top
--Designer: Ethan Saber
--Purpose: top
--Date:     10.27.26
-----------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library work;
use work.memory_pkg.all;
use work.memory_controller_pkg.all;
use work.synchronizer_8bit_pkg.all;
use work.double_dabble_pkg.all;
use bcd_to_sev_seg_pkg.all;

entity top is
    port(
        clock_50mhz: in std_logic;
        i_rst_n: in std_logic; --n denotes active low
        i_sw: in std_logic_vector(7 downto 0);
        i_btn: in std_logic_vector(0 downto 0); --i denotes "i"nput pin button
        HEX0: out std_logic_vector(6 downto 0);
        HEX1: out std_logic_vector(6 downto 0);
        HEX2: out std_logic_vector(6 downto 0);
        o_led: out std_logic_vector(3 downto 0)
    );
end entity top;


architecture arch of top_add_sub is

begin
    U_alu: alu
        port map(
            clk => clock50_mhz,
            reset => i_rst_n,
            a => mem data_out,
            b => input_num,
            op => desired_op,
            result => alu_result

        );


    U_fsm: memory_controller
         port map(
             clk => clock_50,
             reset_n => i_rst_n,
             execute_enable => exe_pulse,
             led_state => o_led,
             mem_write_en =>
             mem_addr => mem_addr,
             en_result_reg => result_pb


    );
   U_bcd_sev_hex0: bcd_to_sev_seg
        port map(
             bcd=> hex_ones,
             sev_seg_display_out => HEX0
   );

   U_bcd_sev_hex1: bcd_to_sev_seg
        port map(
             bcd => hex_tens,
             sev_seg_display_out => HEX1
    );

   U_bcd_sev_hex2: bcd_to_sev_seg
        port map(
            bcd => hex_hundreds,
            sev_seg_display_out => HEX3
    );

    U_double_dabble: double_dabble
        port map(
           result_padded => result,
           ones => bcd,
           tens => bcd,
           hundreds => bcd
    );
    U_memory: memory
        port map(

    );
end arch;
