-- Dr. Kaputa
-- Lab 8: DJ Roomba 3000 

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dj_roomba_3000 is 
  port(
    clk                 : in std_logic;
    reset               : in std_logic;
    execute_btn         : in std_logic;
    sync                : in std_logic;
    led                 : out std_logic_vector(7 downto 0);
    audio_out           : out std_logic_vector(15 downto 0)
  );
end dj_roomba_3000;



architecture beh of dj_roomba_3000 is

    -- signals
    signal pc: std_logic_vector(4 downto 0);
    signal instruction: std_logic_vector(7 downto 0);
    --
    type fsm_state is (idle, fetch, decode, execute, decode_error);
    --state signals
    signal state, state_next : fsm_state;
    -- synchronized button signal
    signal execute_edge : std_logic;

    --
    constant led_o_0      : std_logic_vector(9 downto 0) := "0000000001";
    constant led_o_1      : std_logic_vector(9 downto 0) := "0000000010";
    constant led_o_2      : std_logic_vector(9 downto 0) := "0000000100";
    constant led_o_3      : std_logic_vector(9 downto 0) := "0000001000";
    constant led_o_4      : std_logic_vector(9 downto 0) := "0000010000";
    constant led_o_5      : std_logic_vector(9 downto 0) := "0000100000";
    constant led_o_6      : std_logic_vector(9 downto 0) := "0001000000";
    constant led_o_7      : std_logic_vector(9 downto 0) := "0010000000";
    constant led_o_8      : std_logic_vector(9 downto 0) := "0100000000";
    constant led_o_9      : std_logic_vector(9 downto 0) := "1000000000";
    constant led_o_others : std_logic_vector(9 downto 0) := "1111111111"; --others state incase nothing works*

-------------------------------------------------------------------------------------------------
  -- instruction memory
  component rom_instructions
    port(
      address    : in std_logic_vector (4 DOWNTO 0);
      clock      : in std_logic  := '1';
      q          : out std_logic_vector (7 DOWNTO 0)
    );
  end component;
  
  -- data memory
  component rom_data
    port(
      address  : in std_logic_vector (13 DOWNTO 0);
      clock    : in std_logic  := '1';
      q        : out std_logic_vector (15 DOWNTO 0)
    );
  end component;
  
signal data_address  : std_logic_vector(13 downto 0);

begin

-- data instantiation
u_rom_data_inst : rom_data
  port map (
    address    => data_address,
    clock      => clk,
    q          => audio_out
  );

u_rom_instruction_inst: rom_instructions
  port map(
    address  => pc,
    clock    => clk,
    q        => instruction
);
-- synchronizer inst
    u_execute_sync: entity work.rising_edge_synchronizer
        port map(
            clk   => clk,
            reset => reset,
            input => execute_btn,
            edge  => execute_edge
        );
  -- loop audio file
  --process(clk,reset)
  --begin
    --if (reset = '1') then
      --data_address <= (others => '0');
    --elsif (clk'event and clk = '1') then
      --if (sync = '1') then
        --data_address <= std_logic_vector(unsigned(data_address) + 1 );
      --end if;
    --end if;
  --end process;

  --led <= "10101010";

  --audio file control
    process (clk, sync)
        begin
        if (reset = '1') then
            data_address <= (others => '0');
        if sync = '1' and play = '1' then
            data_address <= std_logic_vector(unsigned(data_address) + 1 );
        end if;
       end if;
    end process;

 state_reg:   process (clk, reset_n) --process for clock and reset
    begin
        if (reset_n ='0') then -- if reset is logic high then the state gets idle which is names wait1 in this case
            state <= idle;
        elsif (clk'event and clk='1') then --if we have a rising edge while clk then we can continue to next state based on inputs
            state <= state_next; -- don't forget that state needs the next state!
        end if;
    end process;
-- next state logic to control player
fsm_logic: process(sync, current_state) is
    begin
--default values to prevent latches

    case(state) is
        when idle=>
        led <= led_o_0;
        if (execute_edge ='1') then
            state_next <= fetch;
        end if;

        when fetch =>
        led <= led_o_1;
        pc <= std_logic_vector(unsigned(pc)+1); --increment pc
        state_next<= decode;

        when decode=>
        led <= led_o_2;
        case instruction(7 downto 6) is
            when "00" => --play
            state_next <= execute;
            when  "01" => --pause
            state_next <= execute;
            when "10" => --seek
                if instruction(4 downto 0)="00000" then
                    state_next <= decode_error;
                else
                    state_next <= execute;
                end if;
            when "11" => -- stop (go back to idle)
            state_next <= execute;
        end case;
        when execute =>
             case instruction(7 downto 6) is
                 when "00" =>  --play
                 repeat_enable <= instruction(5);
                 playing <= 1;
                 when "01" =>  --pause
                 playing <= 0;
                 when "10" =>  --seek
                 data_address <= instruction(4 downto 0) & "000000000"; --SK[4:0]

                 when "11" =>  --stop
                 playing <= '0';
                 data_address <= (others => '0'); --all go to starting point or zero

                 when others => null;

             end case;
             state_next <= idle;

        when decode_error =>
        state_next <= idle;



    end case;
end process;

end beh;