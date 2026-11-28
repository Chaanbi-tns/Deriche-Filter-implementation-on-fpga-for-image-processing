library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Testbench du filtre de Deriche 1D (filtre1d) : N=8 bits/pixel, M=8 (ligne de 256 pixels), P=25.
-- Test 1 : impulsion (pixel 128 = 255, les autres a 0), gamma = 4 ("100", soit 0.5).
-- Test 2 : echelon (pixels 0..127 a 0, 128..255 a 255), meme gamma.
-- Test 3 : impulsion avec gamma = 6 ("110", soit 0.75) : reponse plus longue.
-- Chaque test commence par un reset. Les 256 pixels de sortie sont affiches dans la console (report).
entity tb_filtre1d is
end entity;

architecture sim of tb_filtre1d is

   constant N : integer := 8;
   constant M : integer := 8;
   constant P : integer := 25;
   constant LIGNE : integer := 2**M;       -- 256 pixels par ligne
   constant T_CLK : time := 10 ns;

   signal reset_c    : std_logic := '1';
   signal reset_d    : std_logic := '1';
   signal clk        : std_logic := '0';
   signal enable_in  : std_logic := '0';
   signal gamma      : std_logic_vector(2 downto 0) := "100";
   signal X          : std_logic_vector(N-1 downto 0) := (others => '0');
   signal Y          : std_logic_vector(N-1 downto 0);
   signal data_in    : std_logic_vector(P-1 downto 0) := (others => '0');
   signal data_out   : std_logic_vector(P-1 downto 0);
   signal enable_out : std_logic;

   signal test_en_cours : integer := 0;
   signal fin           : boolean := false;

begin

   clk <= not clk after T_CLK/2 when not fin else clk;

   DUT : entity work.filtre1d
      generic map (N => N, M => M, P => P)
      port map (
         reset_c    => reset_c,
         reset_d    => reset_d,
         clk        => clk,
         enable_in  => enable_in,
         gamma      => gamma,
         X          => X,
         Y          => Y,
         data_in    => data_in,
         data_out   => data_out,
         enable_out => enable_out
      );

   ----------------------------------------------------------------------
   -- Stimuli
   ----------------------------------------------------------------------
   stim : process

      -- Envoie une ligne de 256 pixels : type = 0 impulsion, 1 echelon
      procedure envoyer_ligne(type_signal : integer) is
         variable v : integer;
      begin
         for i in 0 to LIGNE-1 loop
            if type_signal = 0 then
               if i = 128 then v := 255; else v := 0; end if;
            else
               if i >= 128 then v := 255; else v := 0; end if;
            end if;
            wait until rising_edge(clk);
            enable_in <= '1';
            X         <= std_logic_vector(to_unsigned(v, N));
            data_in   <= std_logic_vector(to_unsigned(i, P));
         end loop;
         wait until rising_edge(clk);
         enable_in <= '0';
         X         <= (others => '0');
      end procedure;

      procedure faire_reset is
      begin
         reset_c <= '1';
         reset_d <= '1';
         enable_in <= '0';
         for k in 1 to 5 loop
            wait until rising_edge(clk);
         end loop;
         reset_c <= '0';
         reset_d <= '0';
         wait until rising_edge(clk);
      end procedure;

      procedure attendre_sortie is
      begin
         -- la ligne ressort apres ~1350 coups d'horloge (delai de 1344 de la memoire LIFO) + 256 pixels
         for k in 1 to 1900 loop
            wait until rising_edge(clk);
         end loop;
      end procedure;

   begin
      -- Test 1 : impulsion, gamma = 0.5
      test_en_cours <= 1;
      gamma <= "100";
      faire_reset;
      envoyer_ligne(0);
      attendre_sortie;

      -- Test 2 : echelon, gamma = 0.5
      test_en_cours <= 2;
      gamma <= "100";
      faire_reset;
      envoyer_ligne(1);
      attendre_sortie;

      -- Test 3 : impulsion, gamma = 0.75
      test_en_cours <= 3;
      gamma <= "110";
      faire_reset;
      envoyer_ligne(0);
      attendre_sortie;

      report "Fin des 3 tests." severity note;
      fin <= true;
      wait;
   end process;

   ----------------------------------------------------------------------
   -- Moniteur : affiche chaque pixel de sortie valide
   ----------------------------------------------------------------------
   moniteur : process(clk)
      variable k : integer := 0;
      variable t_prec : integer := 0;
   begin
      if rising_edge(clk) then
         if test_en_cours /= t_prec then
            k := 0;
            t_prec := test_en_cours;
         end if;
         if enable_out = '1' then
            report "test " & integer'image(test_en_cours) &
                   " : sortie[" & integer'image(k) & "] = " &
                   integer'image(to_integer(unsigned(Y)));
            k := k + 1;
         end if;
      end if;
   end process;

end architecture;
