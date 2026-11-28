--------------------------------------------------------------------------------
-- Company: ENIT - Génie Electrique - Microélectronique
-- Engineer: Riadh Bourguiba
--
-- Create Date:    19:00:27 11/06/07
-- Module Name:    filtre1d
--------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_signed.all;

library work;
use work.pack.all;

entity filtre1d is
   generic (
      N : integer;  --Nb. de bits par pixel
      M : integer;  --Nb. de lignes d'adresse de la mémoire LIFO
      P : integer   --Nb. de bits de data
   );
   port (
      --Contrôles        
      reset_c    : in  std_logic;
      reset_d    : in  std_logic;
      clk        : in  std_logic;
      enable_in  : in  std_logic;
      gamma      : in  std_logic_vector(  2 downto 0);
      --Echantillons        
      X          : in  std_logic_vector(N-1 downto 0);
      Y          : out std_logic_vector(N-1 downto 0);
      --Autres signaux        
      data_in    : in  std_logic_vector(P-1 downto 0);
      data_out   : out std_logic_vector(P-1 downto 0);
      enable_out : out std_logic
  );
end entity;

architecture a of filtre1d is

   signal X0      : std_logic_vector(N-1 downto 0);
   signal X2      : std_logic_vector(N-1 downto 0);
   signal X3      : std_logic_vector(N-1 downto 0);
   signal x5      : std_logic_vector(N-1 downto 0);
   
   signal enable0 : std_logic;
   signal enable2 : std_logic;
   signal enable3 : std_logic;
   signal enable5 : std_logic;

   signal data0   : std_logic_vector(P-1 downto 0);
   signal data1   : std_logic_vector(P-1 downto 0);
   signal data2   : std_logic_vector(P-1 downto 0);
   signal data3   : std_logic_vector(P-1 downto 0);
   signal data4   : std_logic_vector(P-1 downto 0);
   signal data5   : std_logic_vector(P-1 downto 0);
   signal data6   : std_logic_vector(P-1 downto 0);

begin

   X0      <= X;
   enable0 <= enable_in;

   cell1 : cellule2
   generic map(
      N => N
   )
   port map(        
      reset      => reset_d,
      clk        => clk,
      enable_in  => enable0,
      gamma      => gamma,
      X          => X0,
      Y          => X2,
      enable_out => enable2
   );

   mem : LIFO
   generic map(
      N => N,
      M => M
   )
   port map(
      reset      => reset_d,
      clk        => clk,
      enable_in  => enable2,
      --Port d'entrée      
      data_in    => X2,
      --Port de sortie      
      data_out   => X3,
      enable_out => enable3      
   );

   cell2 : cellule2
   generic map(
      N => N
   )
   port map(
       reset     => reset_d,
       clk       => clk,
       enable_in => enable3,
       gamma     => gamma,
       X         => X3,
       Y         => X5,
      enable_out => enable5
   );

   Y <= X5;

   enable_out <= enable5;

   data0 <= data_in;

   process(reset_c,clk)
   begin
      if (reset_c='1')
         then data1 <= (others=>'0');--init pas bonnes?
              data2 <= (others=>'0');
              data3 <= (others=>'0');
              data4 <= (others=>'0');
              data5 <= (others=>'0');
              data6 <= (others=>'0');
         else if (clk'event and clk='1')
                 then data1 <= data0;
                      data2 <= data1;
                      data3 <= data2;
                      data4 <= data3;
                      data5 <= data4;
                      data6 <= data5;
                 else data1 <= data1;
                      data2 <= data2;
                      data3 <= data3;
                      data4 <= data4;
                      data5 <= data5;
                      data6 <= data6;
              end if;
      end if;
   end process;

   data_out <= data5;

end a;
