library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

library work;
use work.pack.all;

entity zoom is
   generic(
      --Window size :
      Wind_Width : integer :=  512;
      Wind_Height: integer :=  512;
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
      enable_in     : in  std_logic;
      col_in        : in  std_logic_vector(11-1 downto 0);
      lin_in        : in  std_logic_vector(11-1 downto 0);     
      Y_out         : out std_logic_vector( 8-1 downto 0);
      HSync_out     : out std_logic;
      VSync_out     : out std_logic;
      blank_out     : out std_logic;
      enable_out    : out std_logic;
      col_out       : out std_logic_vector(11-1 downto 0);
      lin_out       : out std_logic_vector(11-1 downto 0)
   );
end entity;

architecture a of zoom is

   --Ces constantes passent mal à la synthèse avec Vivado, je les ai donc contournées...
   constant H_start: integer := H_pal_ar+H_nb/2-(Wind_Width /2);
   constant H_end  : integer := H_pal_ar+H_nb/2+(Wind_Width /2);
   constant V_start: integer := V_pal_ar+V_nb/2-(Wind_Height/2);
   constant V_end  : integer := V_pal_ar+V_nb/2+(Wind_Height/2);

   signal VSync_reg    : std_logic;
   signal write0       : std_logic;
   signal write1       : std_logic;
   signal read0        : std_logic;
   signal read1        : std_logic;
   signal enable       : std_logic;
   signal enable_reg   : std_logic;
   signal WData        : std_logic_vector( 8-1 downto 0);
   signal RData        : std_logic_vector( 8-1 downto 0);
   signal RData0       : std_logic_vector( 8-1 downto 0);
   signal RData1       : std_logic_vector( 8-1 downto 0);
   signal WAddr        : std_logic_vector(16-1 downto 0);
   signal RAddr        : std_logic_vector(16-1 downto 0);
   signal RAddr_tmp    : std_logic_vector(18-1 downto 0);
   signal Addr0        : std_logic_vector(16-1 downto 0);
   signal Addr1        : std_logic_vector(16-1 downto 0);
   signal sel          : std_logic;
   signal controls     : std_logic_vector(26-1 downto 0);
   signal controls_reg : std_logic_vector(26-1 downto 0);

begin

   process(VSync_in,clk)
   begin
      if (clk'event and clk='1')
         then    if (VSync_in ='0') then WAddr <= (others=>'0');
              elsif (enable_in='1') then WAddr <= WAddr+1;
              else WAddr <= WAddr;
              end if;
         else WAddr <= WAddr;
      end if;
   end process;
   
   process(VSync_in,clk)
   begin
      if (clk'event and clk='1')
         then    if (VSync_in ='0') then RAddr_tmp <= (others=>'0');--(0=>'1',others=>'0');
              elsif (enable   ='1') then RAddr_tmp <= RAddr_tmp+1;
              else RAddr_tmp <= RAddr_tmp;
              end if;
         else RAddr_tmp <= RAddr_tmp;
      end if;
   end process;   
   
   RAddr <= RAddr_tmp(17 downto 10)&RAddr_tmp(8 downto 1);
   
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
         then if ((VSync_in='0') and (VSync_reg='1'))
                 then sel <= not sel;
                 else sel <= sel;
              end if;
         else sel <= sel;
      end if;
   end process;
   
   write0 <= enable_in when sel='0' else '0';
   Addr0  <= WAddr     when sel='0' else RAddr;

   write1 <= enable_in when sel='1' else '0';
   Addr1  <= WAddr     when sel='1' else RAddr;
   
   WData  <= Y_in;
   RData  <= RData0 when sel='1' else RData1;

   RAM0 : RAM_Xilinx
          port map(
             clka  => clk,
             wea   => write0,
             addra => Addr0,
             dina  => WData,
             douta => RData0
          );

   RAM1 : RAM_Xilinx
          port map(
             clka  => clk,
             wea   => write1,
             addra => Addr1,
             dina  => WData,
             douta => RData1
          );
              
   process(clk)
   begin
      if (clk'event and clk='1')
         then if (    (col_in>=160+1024/2-512/2-1) and (col_in<160+1024/2+512/2-1)
                  and (lin_in>= 29+ 768/2-512/2-1) and (lin_in< 29+ 768/2+512/2-1))
                 -- (    (col_in>=H_start-1) and (col_in<H_end-1)
                 --  and (lin_in>=V_start-1) and (lin_in<H_end-1))
                 then enable<='1';
                 else enable<='0';
              end if;
         else enable<=enable;
      end if;
   end process;
   
   -- enable <= '1' when (    (col_in>=160+1024/2-512/2) and (col_in<160+1024/2+512/2)
                       -- and (lin_in>= 29+ 768/2-512/2) and (lin_in< 29+ 768/2+512/2)) else '0';
                       
   Y_out <= RData when enable_reg='1' else (others=>'0');

   controls <= lin_in & col_in & enable & blank_in & VSync_in & HSync_in;
 
   process(clk)
   begin
      if (clk'event and clk='1')
         then controls_reg <= controls;
         else controls_reg <= controls_reg;
      end if;
   end process;

   enable_reg <= controls_reg(3);
   
   HSync_out  <= controls_reg(0);
   VSync_out  <= controls_reg(1);
   blank_out  <= controls_reg(2);
   enable_out <= controls_reg(3);
   col_out    <= controls_reg(14 downto  4);
   lin_out    <= controls_reg(25 downto 15);
   
end a;