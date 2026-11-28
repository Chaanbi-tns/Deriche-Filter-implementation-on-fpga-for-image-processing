library ieee;
use ieee.std_logic_1164.all;

package pack is

   component RAM_Xilinx
      port (
       clka  : in  std_logic;
       wea   : in  std_logic;
       addra : in  std_logic_vector(15 downto 0);
       dina  : in  std_logic_vector( 7 downto 0);
       douta : out std_logic_vector( 7 downto 0)
      );
   end component;

   -- component RAM_sync2
      -- generic(
         -- M : integer; --nb de bits d'addresse
         -- N : integer  --nb de bits de donnée
      -- );
      -- port(
         ----Contrôles
         -- clk         : in  std_logic;
         ----Port d'écriture
         -- write       : in  std_logic;
         -- address_in  : in  std_logic_vector(M-1 downto 0);
         -- data_in     : in  std_logic_vector(N-1 downto 0);
         ----Port de lecture
         -- read        : in  std_logic;
         -- address_out : in  std_logic_vector(M-1 downto 0);
         -- data_out    : out std_logic_vector(N-1 downto 0)
      -- );
   -- end component;

   component cellule1
       generic (
          N : integer
       );
       port (
           reset      : in  std_logic;
           clk        : in  std_logic;
           enable_in  : in  std_logic;
           gamma      : in  std_logic_vector(  2 downto 0);
           X          : in  std_logic_vector(N-1 downto 0);
           Y          : out std_logic_vector(N-1 downto 0);
           enable_out : out std_logic        
       );
   end component;

   component cellule2
       generic (
          N : integer
       );
       port (
           reset      : in  std_logic;
           clk        : in  std_logic;
           enable_in  : in  std_logic;
           gamma      : in  std_logic_vector(  2 downto 0);
           X          : in  std_logic_vector(N-1 downto 0);
           Y          : out std_logic_vector(N-1 downto 0);
           enable_out : out std_logic        
       );
   end component;
   
   component LIFO
      generic(
         N : integer := 16;   --Largeur des données
         M : integer :=  8    --Largeur des adresses
      );
      port(
         reset      : in  std_logic;
         clk        : in  std_logic;
         enable_in  : in  std_logic;
          --Port d'entrée      
         data_in    : in  std_logic_vector(N-1 downto 0);
         --Port de sortie      
         data_out   : out std_logic_vector(N-1 downto 0);
         enable_out : out std_logic        
       );
   end component;   
   
   component filtre1d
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
   end component;
   
end package;
