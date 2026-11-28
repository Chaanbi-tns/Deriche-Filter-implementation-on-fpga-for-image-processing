library ieee;
use ieee.std_logic_1164.all;

library work;
use work.pack.all;
 
entity video_operators is
   port(
      reset         : in  std_logic;
      clk           : in  std_logic;
      Y_in          : in  std_logic_vector( 8-1 downto 0);
      HSync_in      : in  std_logic;
      VSync_in      : in  std_logic;
      blank_in      : in  std_logic;
      enable_in     : in  std_logic;
      col_in        : in  std_logic_vector(11-1 downto 0);
      lin_in        : in  std_logic_vector(11-1 downto 0); 
      g2            : in  std_logic;
      g1            : in  std_logic;
      g0            : in  std_logic; 
      Y_out         : out std_logic_vector( 8-1 downto 0);
      HSync_out     : out std_logic;
      VSync_out     : out std_logic;
      blank_out     : out std_logic;
      enable_out    : out std_logic;
      col_out       : out std_logic_vector(11-1 downto 0);
      lin_out       : out std_logic_vector(11-1 downto 0)
   );
end entity;

architecture a of video_operators is

   signal controls_in  : std_logic_vector(25-1 downto 0);
   signal controls_out : std_logic_vector(25-1 downto 0);
   signal gamma        : std_logic_vector( 3-1 downto 0);

   begin
   
   gamma <= g2&g1&g0;

   filtre : filtre1d
            generic map(
               N => 8,  --Nb. de bits par pixel
               M => 8,  --Nb. de lignes d'adresse de la mémoire LIFO
               P => 25  --Nb. de bits de data
            )
            port map(
               --Contrôles        
               reset_c    => reset,
               reset_d    => reset,
               clk        => clk,
               enable_in  => enable_in,
               gamma      => gamma,
               --Echantillons        
               X          => Y_in,
               Y          => Y_out,
               --Autres signaux        
               data_in    => controls_in,
               data_out   => controls_out,
               enable_out => enable_out
           );

  controls_in <= lin_in & col_in  & blank_in & VSync_in & HSync_in;
  HSync_out   <= controls_out(0);
  VSync_out   <= controls_out(1);
  blank_out   <= controls_out(2);
  col_out     <= controls_out(13 downto  3);
  lin_out     <= controls_out(24 downto 14);
  
end a;