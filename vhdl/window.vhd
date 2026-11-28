library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity window is
   generic(
      --Window size :
      Wind_Width : integer :=  256;
      Wind_Height: integer :=  256;
      --Resolution : 1024x768
      H_pal_av   : integer :=   24;   --Durée du palier avant
      H_dur_sync : integer :=  136;   --Durée de l'impulsion de synchronisation
      H_pal_ar   : integer :=  160;   --Durée du palier arrière
      H_nb       : integer := 1024;   --Nombre de pixels par ligne      
                              
      V_pal_av   : integer :=    3;   --Durée du palier avant
      V_dur_sync : integer :=    6;   --Durée de l'impulsion de synchronisation
      V_pal_ar   : integer :=   29;   --Durée du palier arrière
      V_nb       : integer :=  768    --Nombre de lignes par image
   );
   port(
      clk           : in  std_logic;
      Y_in          : in  std_logic_vector( 8-1 downto 0);
      HSync_in      : in  std_logic;
      VSync_in      : in  std_logic;
      blank_in      : in  std_logic;
      Y_out         : out std_logic_vector( 8-1 downto 0);
      HSync_out     : out std_logic;
      VSync_out     : out std_logic;
      blank_out     : out std_logic;
      enable_out    : out std_logic;
      col_out       : out std_logic_vector(11-1 downto 0);
      lin_out       : out std_logic_vector(11-1 downto 0)

   );
end entity;

architecture a of window is

   --Ces constantes passent mal à la synthèse avec Vivado, je les ai donc contournées...
   constant H_start: integer := H_pal_ar+(H_nb/2)-(Wind_Width /2);
   constant H_end  : integer := H_pal_ar+(H_nb/2)+(Wind_Width /2);
   constant V_start: integer := V_pal_ar+(V_nb/2)-(Wind_Height/2);
   constant V_end  : integer := V_pal_ar+(V_nb/2)+(Wind_Height/2);

   signal Y            : std_logic_vector( 8-1 downto 0);
   signal enable       : std_logic;
   signal col          : std_logic_vector(11-1 downto 0);
   signal lin          : std_logic_vector(11-1 downto 0);
   signal controls     : std_logic_vector( 3-1 downto 0);
   signal controls_reg : std_logic_vector( 3-1 downto 0);
   signal HSync_reg    : std_logic;
   signal VSync_reg    : std_logic;

begin

   process(clk)
   begin
      if (clk'event and clk='1')
         then HSync_reg <= HSync_in;
         else HSync_reg <= HSync_reg;
      end if;
   end process;
   
   process(clk)
   begin
      if (clk'event and clk='1')
         then if ((HSync_in='1') and (HSync_reg='0'))
                 then col <= (0=>'1',others=>'0');
                 else col <= col+1;
              end if;
         else col <= col;
      end if;
   end process; 
   
   process(clk)
   begin
      if (clk'event and clk='1')
         then VSync_reg <= VSync_in;
         else VSync_reg <= VSync_reg;
      end if;
   end process;
   
   process(clk)
   begin
      if (clk'event and clk='1')
         then    if ((VSync_in='1') and (VSync_reg='0'))
                    then lin <= (0=>'1',others=>'0');
              elsif ((HSync_in='1') and (HSync_reg='0'))
                    then lin <= lin+1;
              else lin <= lin;
              end if;
         else lin <= lin;
      end if;
   end process;
    
   process(clk)
   begin
      if (clk'event and clk='1')
         then if --(    (col>=160+1024/2-256/2) and (col<160+1024/2+256/2)
                 -- and (lin>= 29+ 768/2-256/2) and (lin< 29+ 768/2+256/2))
                 (    (col>=544) and (col<800)
                  and (lin>=285) and (lin<541))
                 -- (    (col>=H_start) and (col<H_end)
                 --  and (lin>=V_start) and (lin<H_end))
                 then Y<=Y_in         ; enable<='1';
                 else Y<=(others=>'0'); enable<='0';
              end if;
         else Y<=Y; enable<=enable;
      end if;
   end process;
   
   Y_out    <= Y;

   controls <=  blank_in & VSync_in & HSync_in;
 
   process(clk)
   begin
      if (clk'event and clk='1')
         then controls_reg <= controls;
         else controls_reg <= controls_reg;
      end if;
   end process;

   HSync_out  <= controls_reg(0);
   VSync_out  <= controls_reg(1);
   blank_out  <= controls_reg(2);
   enable_out <= enable;
   col_out    <= col;
   lin_out    <= lin;
   
end a;