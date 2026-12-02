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
        -----------------------------------------
        i_sw: in std_logic_vector(9 downto 0);
        ---------------------------------------------
        i_btn: in std_logic_vector(0 downto 0); --execute button
        HEX0: out std_logic_vector(6 downto 0);
        HEX1: out std_logic_vector(6 downto 0);
        HEX2: out std_logic_vector(6 downto 0);
        o_led: out std_logic_vector(3 downto 0)
    );
end entity top;


architecture arch of top_add_sub is

    --synchronized inputs
    signal i_sw_sync :std_logic_vector(7 downto 0);
    signal i_btn_sync :std_logic;
    signal i_exe_pulse :std_logic;
    signal i_ben_sync_d :std_logic;
--------------------------------------------------------------------------
    --create alias: alt name for existing named entity (signal)
--------------------------------------------------------------------------
    alias i_num: std_logic_vector(7 downto 0) is i_sw_sync(7 downto 0);
    alias i_op:  std_logic_vector(1 downto 0) is i_sw_sync(9 downto 0);
---------------------------------------------------------------------------
    --alu signals
---------------------------------------------------------------------------
    signal alu_result: std_logic_vector(7 downto 0);
    signal result_reg: std_logic_vector(7 downto 0);
    signal mem_dout: std_logic_vector(7 downto 0);
    signal mem_addr: std_logic_vector(1 downto 0);
    signal mem_write_en: std_logic_vector(0 downto 0);
    signal en_result_reg: std_logic_vector(0 downto 0);

----------------------------------------------------------------------------
    --display signals
---------------------------------------------------------------------------
    signal bcd_ones, bcd_tens, bcd_hundreds: std_logic_vector(3 downto 0);

begin
    U_alu: alu
        port map(
            clk => clock50_mhz,
            reset => i_rst_n,
            a => mem_dout,
            b => i_num,--left 8 most
            op => i_op, --2 right most
            result => alu_result

        );
---------------------------------------
    --see process below for reg control
---------------------------------------

    U_fsm: memory_controller
         port map(
             clk => clock_50,
             reset_n => i_rst_n,
             execute_enable => exe_pulse,
             led_state => o_led,
             mem_write_en => mem_write_en,
             mem_addr => mem_addr,
             en_result_reg => en_result_reg


    );
   U_bcd_sev_hex0: bcd_to_sev_seg
        port map(
             bcd=> bcd_ones,
             sev_seg_display_out => HEX0
   );

   U_bcd_sev_hex1: bcd_to_sev_seg
        port map(
             bcd => bcd_tens,
             sev_seg_display_out => HEX1
    );

   U_bcd_sev_hex2: bcd_to_sev_seg
        port map(
            bcd => bcd_hundreds,
            sev_seg_display_out => HEX2
    );

    U_double_dabble: double_dabble
        port map(
           result_padded => result,
           ones => bcd_ones,
           tens => bcd_tens,
           hundreds => bcd_hundreds
    );
    U_memory: memory
        generic map(
           addr_width => 2,
           data_width => 8
    )
        port map(
           clk => clk_50mhz,
           we => mem_write_en,
           addr => mem_addr,
           din => result_reg,
           dout => mem_dout
    );

    U_sync_sw: synchronizer_8bit
       generic map(
          bits => 10
    )
       port map(
          clk => clk_50mhz,
          reset=> i_rst_n,
          async_in => i_sw,
          async_out => i_sw_sync
    );
    U_sync_ben: synchronizer_8bit
       generic map( bits => 1)
       port map(
          clk=> clock_50mhz,
          reset => i_rst_n,
          async_in => (0=>i_btn),
          sync_out=>i_btn_sync
    );

    edge_detector: process(clock_50mhz)
    begin
        if rising_edge(clock_50mhz) then
           btn_sync_d <= btn_sync;
        end if;
    end process;
    exe_pulse <= btn_sync and not btn_sync_d;

    result_reg: process(clock_50mhz) is
    begin
    if(rising_edge(clock_50mhz)) then
      if(i_rst_n = '0') then
        result_reg <= (others => '0');
      elsif en_result_reg = '1' then
            result_reg <= alu_result;
      end if;
    end if;
   end process;

end arch;
