library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_encodeur is
end entity;

architecture sim of tb_encodeur is

  constant N : integer := 4;   -- 4 bits de LEDs pour observer facilement

  signal i_clk   : std_logic := '0';
  signal i_rst_n : std_logic := '0';
  signal i_ch_a  : std_logic := '0';
  signal i_ch_b  : std_logic := '0';
  signal i_pb    : std_logic := '1';     -- bouton reset (actif bas)
  signal o_leds  : std_logic_vector(N-1 downto 0);

  constant CLK_PERIOD : time := 20 ns;   -- horloge 50 MHz

begin

  --------------------------------------------------------------------
  -- Horloge 50 MHz
  --------------------------------------------------------------------
  clk_proc : process
  begin
    while true loop
      i_clk <= '0';
      wait for CLK_PERIOD/2;
      i_clk <= '1';
      wait for CLK_PERIOD/2;
    end loop;
  end process;

  --------------------------------------------------------------------
  -- Instanciation de l'encodeur
  --------------------------------------------------------------------
  dut : entity work.encodeur
    generic map(
      N => N
    )
    port map(
      i_clk   => i_clk,
      i_rst_n => i_rst_n,
      i_ch_a  => i_ch_a,
      i_ch_b  => i_ch_b,
      i_pb    => i_pb,
      o_leds  => o_leds
    );

  --------------------------------------------------------------------
  -- Stimuli : reset + pas dans un sens puis dans l'autre
  --------------------------------------------------------------------
  stim_proc : process
  begin
    -- Reset global
    i_rst_n <= '0';
    i_pb    <= '1';
    i_ch_a  <= '0';
    i_ch_b  <= '0';
    wait for 2 us;

    i_rst_n <= '1';
    wait for 2 us;

    ----------------------------------------------------------------
    -- Sens 1 : A avance sur B
    ----------------------------------------------------------------
    i_ch_a <= '0'; i_ch_b <= '0'; wait for 5 us;
    i_ch_a <= '1'; i_ch_b <= '0'; wait for 5 us;
    i_ch_a <= '1'; i_ch_b <= '1'; wait for 5 us;
    i_ch_a <= '0'; i_ch_b <= '1'; wait for 5 us;
    i_ch_a <= '0'; i_ch_b <= '0'; wait for 10 us;

    ----------------------------------------------------------------
    -- Sens 2 : B avance sur A
    ----------------------------------------------------------------
    i_ch_a <= '0'; i_ch_b <= '1'; wait for 5 us;
    i_ch_a <= '1'; i_ch_b <= '1'; wait for 5 us;
    i_ch_a <= '1'; i_ch_b <= '0'; wait for 5 us;
    i_ch_a <= '0'; i_ch_b <= '0'; wait for 10 us;

    ----------------------------------------------------------------
    -- Test bouton reset (i_pb actif bas)
    ----------------------------------------------------------------
    i_pb <= '0'; wait for 5 us;
    i_pb <= '1';

    -- Fin de simulation
    wait for 50 us;
    wait;
  end process;

end architecture;
