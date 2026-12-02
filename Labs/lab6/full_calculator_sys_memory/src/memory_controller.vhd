--------------------------------------------------------------------------------------
--Designer:               Ethan Saber
--Purpose:                Controls states of memory
--Original Date Created:  11.17.26
--Date Modified:          11.19.26
--------------------------------------------------------------------------------------


library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
    package memory_controller_pkg is
      component memory_controller is
        port(
        clk                 :in std_logic;
        reset_n             :in std_logic;
        execute_enable      :in std_logic;
        -----------------------------------------------------
        led_state          :out std_logic_vector(4 downto 0);
        mem_write_en       :out std_logic_vector(0 downto 0);
        mem_addr           :out std_logic_vector(1 downto 0);
        en_result_reg      :out std_logic_vector(0 downto 0)

);
    end component;
    end package memory_controller_pkg;
library ieee;
use ieee.std_logic_1164;
use ieee.numeric_std.all;
    ENTITY memory_controller is

       port(

         clk                :in std_logic;
         reset_n            :in std_logic;
         execute_enable     :in std_logic;

         led_state          :out std_logic_vector(4 downto 0);
         mem_write_en       :out std_logic_vector(0 downto 0);
         mem_addr           :out std_logic_vector(1 downto 0);
         en_result_reg      :out std_logic_vector(0 downto 0)
    );
    end memory_controller; --end entity; works too

    ARCHITECTURE beh OF memory_controller IS

    TYPE fsm_states IS (current_state, idle, reset_state, write_first, write_second, write_third);
    signal addr_cnt :unsigned(1 downto 0):= "00";

    signal current_state, next_state: fsm_states;
    constant led_o_0      : std_logic_vector(4 downto 0) := "00001";
    constant led_o_1      : std_logic_vector(4 downto 0) := "00010";
    constant led_o_2      : std_logic_vector(4 downto 0) := "00100";
    constant led_o_3      : std_logic_vector(4 downto 0) := "01000";
    constant led_o_4      : std_logic_vector(4 downto 0) := "10000";
    constant led_o_others : std_logic_vector(4 downto 0) := "11111"; --others state incase nothing works*
    constant true         : std_logic_vector(0 downto 0) := "1";
    constant false        : std_logic_vector(0 downto 0) := "0";

    begin
    -------------------------------------------------------------
    --State machine transitions (state_change) + address counter
    -------------------------------------------------------------
    state_change: process(reset_n, clk)
    begin
       if (reset_n = '0') then
           current_state <= idle;
           addr_cnt <= "00";
       elsif rising_edge(clk) then
           current_state <= next_state;
        if current_state = write_first or
          current_state = write_second or
          current_state = write_third then
          addr_cnt <= addr_cnt + 1;
       end if;
     end if;
    end process;
    --------------------------------------------------------------
    --end state_change process
    -------------------------------------------------------------



    -------------------------------------------------------------
    --BEGIN actual fsm logic
    -------------------------------------------------------------

    fsm_logic: process(current_state, execute_enable,addr_cnt) is

    BEGIN
    ----------------------------------------------------------------
    --no latches so defaults here
         next_state    <= current_state;
        mem_write_en  <= false;
        en_result_reg <= false;
        mem_addr      <= "00";
        led_state     <= "00000";
    ----------------------------------------------------------------
    case(current_state) IS
        when idle => state_led <= led_o_0;
        mem_write_en <= false;
        en_result_reg <= false;
        mem_addr <= std_logic_vector(addr_cnt);
        led_state <= led_o_0;
            --need if statement for if execute_enable = 1 go to state idle
            if execute_enable = '1' then
              case addr_cnt is
                 when "00" => next_state <= write_first;
                 when "01" => next_state <= write_second;
                 when "10" => next_state <= write_third;
                 when others=> next_state <= write_first;
              end case;
            else
              next_state <= idle;
            end if;

        when reset_state
            mem_write_en <= true;
            led_state <= led_o_1;
            en_result_reg <= false;
            mem_addr <= "00";
            next_state <= idle;
        when write_first
            mem_write_en <= true;
            led_state <= led_o_2;
            en_result_reg <= true;
            mem_addr <= "01";
            next_state <= idle;
        when write_second
             mem_write_en <= true;
             led_state <= led_o_3;
             en_result_reg <= true;
             mem_addr <= "10";
             next_state <= idle;
        when write_third
             mem_write_en <= true;
             led_state <= led_o_4;
             en_result_reg <= true;
             mem_addr <= "11";
             next_state <= idle;
        when others =>
             mem_write_en <= false;
             led_state <= led_o_others;
             en_result_reg <= false;
             mem_addr <= "00";
             next_state <= idle;
    end case;
end process;
