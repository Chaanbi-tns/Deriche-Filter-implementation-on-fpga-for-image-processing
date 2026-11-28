library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.fixed_float_types.all;
use ieee.fixed_pkg.all;

entity cellule1 is
   generic (
      N : integer
   );
   port (
      reset      : in  std_logic;
      clk        : in  std_logic;
      enable_in  : in  std_logic;
      gamma      : in  std_logic_vector(  2 downto 0);
      x          : in  std_logic_vector(N-1 downto 0);
      y          : out std_logic_vector(N-1 downto 0);
      enable_out : out std_logic        
   );
end entity;

architecture a of cellule1 is

   signal gamma_fxd : ufixed(0+0-1 downto 0-3);
   
   signal x_fxd     : ufixed(N+0-1 downto 0-0);
   signal y_fxd     : ufixed(N+0-1 downto 0-0);

   signal A0        : ufixed(N+0-1 downto 0-0);
   signal A1        : ufixed(N+0-1 downto 0-0);
   signal A2        : ufixed(N+0-1 downto 0-0);
   signal A3        : ufixed(N+0-1 downto 0-0);
           
   signal B0        : ufixed(N+0-1 downto 0-1);
   signal B1        : ufixed(N+0-1 downto 0-1);
   signal B2        : ufixed(N+0-1 downto 0-0);
   signal B3        : ufixed(N+0-1 downto 0-0);
   
   signal C0        : ufixed(N+1-1 downto 0-1);
   signal C1        : ufixed(N+1-1 downto 0-0);
   
   signal D0        : ufixed(N+1-1 downto 0-2);
   signal D1        : ufixed(N+1-1 downto 0-2);

   signal E0        : ufixed(N+2-1 downto 0-2);
        
   signal F0        : ufixed(N+1-1 downto 0-3);
           
   signal G0        : ufixed(N+0-1 downto 0-0);

begin
   
   gamma_fxd <= to_ufixed(gamma,gamma_fxd);
   
   x_fxd     <= to_ufixed(x,x_fxd);
   

   -- Equation : y[n] = gamma*y[n-1] + (1-gamma)*x[n]
   --   avec 1-gamma = 0.(/g1)(/g2)(/g3) + 2^-3
   --   => y[n] = sum_i 2^-i * (g_i ? y[n-1] : x[n])  +  2^-3 * x[n]

   ------------------------------------------------------------------
   -- Etage 1 : multiplexeurs commandés par les bits de gamma
   --   gamma(-i) = '1' -> y[n-1] (rebouclage), '0' -> x[n]
   ------------------------------------------------------------------
   A0 <= y_fxd when gamma_fxd(-1) = '1' else x_fxd;   -- poids 2^-1
   A1 <= y_fxd when gamma_fxd(-2) = '1' else x_fxd;   -- poids 2^-2
   A2 <= y_fxd when gamma_fxd(-3) = '1' else x_fxd;   -- poids 2^-3
   A3 <= x_fxd;                                       -- poids 2^-3

   ------------------------------------------------------------------
   -- Etage 2 : alignement des poids (décalages = simple câblage)
   --   B0 = A0       (ajout d'un bit à 0 en poids 2^-1)
   --   B1 = A1 / 2   (ajout d'un bit à 0 en poids fort)
   ------------------------------------------------------------------
   B0 <= resize(A0, B0'high, B0'low);
   B1 <= to_ufixed('0' & to_slv(A1), B1);
   B2 <= A2;
   B3 <= A3;

   ------------------------------------------------------------------
   -- Etage 3 : premiers additionneurs
   --   C0 = A0 + A1/2  (poids global 2^-1)
   --   C1 = A2 + A3    (poids global 2^-3)
   ------------------------------------------------------------------
   C0 <= B0 + B1;
   C1 <= B2 + B3;

   ------------------------------------------------------------------
   -- Etage 4 : mise au même poids avant l'addition finale
   --   D0 = C0         (poids 2^-1)
   --   D1 = C1 / 4     (poids 2^-3 = 2^-1 * 2^-2)
   ------------------------------------------------------------------
   D0 <= resize(C0, D0'high, D0'low);
   D1 <= to_ufixed("00" & to_slv(C1), D1);

   ------------------------------------------------------------------
   -- Etage 5 : addition finale puis décalage 2^-1 (câblage)
   --   E0 = D0 + D1 ;  F0 = E0 / 2
   ------------------------------------------------------------------
   E0 <= D0 + D1;
   F0 <= to_ufixed(to_slv(E0), F0);

   ------------------------------------------------------------------
   -- Etage 6 : retour à N bits (troncature des 3 bits fractionnaires)
   ------------------------------------------------------------------
   G0 <= resize(F0, G0'high, G0'low,
                overflow_style => fixed_wrap,
                round_style    => fixed_truncate);

   ------------------------------------------------------------------
   -- Registre R : seul élément séquentiel de la boucle récursive.
   -- Gelé quand enable_in = '0' (pas de nouvelle donnée valide).
   ------------------------------------------------------------------
   process(clk)
   begin
      if rising_edge(clk) then
         if reset = '1' then
            y_fxd <= (others => '0');
         elsif enable_in = '1' then
            y_fxd <= G0;
         end if;
      end if;
   end process;


   y <= to_slv(y_fxd);

   process(clk)
   begin
      if rising_edge(clk)
         then if (reset    ='1')
                 then enable_out <= '0';
                 else enable_out <= enable_in;
              end if;
      end if;
   end process;

end a;