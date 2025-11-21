library ieee;
use ieee.std_logic_1164.all;

entity detecteur_front is
  port(
    i_clk   : in  std_logic;
    i_rst_n : in  std_logic;
    i_sig   : in  std_logic;
    o_rise  : out std_logic;
    o_fall  : out std_logic
  );
end entity;

architecture rtl of detecteur_front is
  signal s_d1, s_d2 : std_logic := '0';
begin

  process(i_clk)
  begin
    if rising_edge(i_clk) then
      if i_rst_n = '0' then
        s_d1 <= '0';
        s_d2 <= '0';
      else
        s_d1 <= i_sig;
        s_d2 <= s_d1;
      end if;
    end if;
  end process;

  -- front montant : ancien=0, actuel=1
  o_rise <= '1' when (s_d1 = '1' and s_d2 = '0') else '0';
  -- front descendant : ancien=1, actuel=0
  o_fall <= '1' when (s_d1 = '0' and s_d2 = '1') else '0';

end architecture;
