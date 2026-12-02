-------------------------------------------------------------------------------
-- Dr. Kaputaa
-- synchronizer "8" bit [sub-module]
-- Ethan Saber
-- Updated so bits can be a generic
-------------------------------------------------------------------------------
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

PACKAGE synchronizer_8bit_pkg IS
  COMPONENT synchronizer_8bit IS
      generic(
        bits: integer := 3
      );

      port (
          clk: in std_logic;
          reset: in std_logic;
          async_in: in std_logic_vector(bits-1 downto 0);
          sync_out: out std_logic_vector(bits-1 downto 0)
      );
  END COMPONENT;

END PACKAGE synchronizer_8bit_pkg;
-----------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity synchronizer_8bit is
    generic(
    bits: integer :=3
    );
    port (
        clk: in std_logic;
        reset: in std_logic;
        async_in: in std_logic_vector(bits-1 downto 0);
        sync_out: out std_logic_vector(bits-1 downto 0)
    );
end synchronizer_8bit;

architecture beh of synchronizer_8bit is
    -- signal declarations
    signal flop1: std_logic_vector(bits-1 downto 0);
    signal flop2: std_logic_vector(bits-1 downto 0);

begin
    double_flop: process(reset, clk, async_in)
    begin
        if reset = '0' then
            flop1 <= (others => '0');
            flop2 <= (others => '0');
        elsif rising_edge(clk) then
            flop1 <= async_in;
            flop2 <= flop1;
        end if;
    end process;

    sync_out <= flop2;
end beh; 