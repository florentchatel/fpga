library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity encodeur is
  generic(
    N : integer := 10         -- taille du compteur (nombre de LEDs)
  );
  port(
    i_clk   : in  std_logic;  -- horloge 50 MHz
    i_rst_n : in  std_logic;  -- reset global actif bas
    i_ch_a  : in  std_logic;  -- canal A de l'encodeur
    i_ch_b  : in  std_logic;  -- canal B de l'encodeur
    i_pb    : in  std_logic;  -- bouton pour remettre le compteur à 0 (actif bas)
    o_leds  : out std_logic_vector(N-1 downto 0)  -- valeur du compteur
  );
end entity;

architecture rtl of encodeur is

  -- Signaux des détecteurs de fronts
  signal s_a_rise, s_a_fall : std_logic := '0';
  signal s_b_rise, s_b_fall : std_logic := '0';

  -- Compteur de position
  signal s_count : unsigned(N-1 downto 0) := (others => '0');

  -- Division de fréquence pour ralentir l'échantillonnage
  signal slow_clk    : std_logic := '0';
  signal div_counter : unsigned(15 downto 0) := (others => '0');

  -- 50 MHz / (2 * 50_000) ≈ 500 Hz → période ≈ 2 ms
constant DIVISOR   : integer := 10;  -- pour la SIMU

  --avant la modif on avait :   constant DIVISOR   : integer := 50000;
  component detecteur_front is
    port(
      i_clk   : in  std_logic;
      i_rst_n : in  std_logic;
      i_sig   : in  std_logic;
      o_rise  : out std_logic;
      o_fall  : out std_logic
    );
  end component;

begin

  --------------------------------------------------------------------
  -- Diviseur de fréquence : génère slow_clk à partir de i_clk
  --------------------------------------------------------------------
  process(i_clk)
  begin
    if rising_edge(i_clk) then
      if i_rst_n = '0' then
        div_counter <= (others => '0');
        slow_clk    <= '0';
      else
        if div_counter = to_unsigned(DIVISOR - 1, div_counter'length) then
          div_counter <= (others => '0');
          slow_clk    <= not slow_clk;
        else
          div_counter <= div_counter + 1;
        end if;
      end if;
    end if;
  end process;

  --------------------------------------------------------------------
  -- Détecteurs de fronts sur les voies A et B de l'encodeur
  --------------------------------------------------------------------
  detA : detecteur_front
    port map(
      i_clk   => slow_clk,
      i_rst_n => i_rst_n,
      i_sig   => i_ch_a,
      o_rise  => s_a_rise,
      o_fall  => s_a_fall
    );

  detB : detecteur_front
    port map(
      i_clk   => slow_clk,
      i_rst_n => i_rst_n,
      i_sig   => i_ch_b,
      o_rise  => s_b_rise,
      o_fall  => s_b_fall
    );

  --------------------------------------------------------------------
  -- Compteur quadrature : incrémente / décrémente selon le sens
  --------------------------------------------------------------------
  process(slow_clk)
  begin
    if rising_edge(slow_clk) then
      if i_rst_n = '0' or i_pb = '0' then
        s_count <= (others => '0');
      else
        -- Incrémentation
        if (s_a_rise = '1' and i_ch_b = '0') or
           (s_a_fall = '1' and i_ch_b = '1') then
          s_count <= s_count + 1;

        -- Décrémentation
        elsif (s_b_rise = '1' and i_ch_a = '0') or
              (s_b_fall = '1' and i_ch_a = '1') then
          s_count <= s_count - 1;
        end if;
      end if;
    end if;
  end process;

  --------------------------------------------------------------------
  -- Affichage : LEDs = valeur binaire du compteur
  --------------------------------------------------------------------
  o_leds <= std_logic_vector(s_count);

end architecture;
