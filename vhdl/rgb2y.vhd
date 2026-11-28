library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity rgb2y is
   port (
      clk           : in  std_logic;
      RGB           : in  std_logic_vector(24-1 downto 0);
      HSync_in      : in  std_logic;
      VSync_in      : in  std_logic;
      blank_in      : in  std_logic;
      Y             : out std_logic_vector( 8-1 downto 0);
      HSync_out     : out std_logic;
      VSync_out     : out std_logic;
      blank_out     : out std_logic
   );
end rgb2y;

architecture a of rgb2y is

   signal controls     : std_logic_vector( 3-1 downto 0);
   signal controls_reg : std_logic_vector( 3-1 downto 0);
   signal r            : std_logic_vector(11-1 downto 0);
   signal g            : std_logic_vector(11-1 downto 0);
   signal b            : std_logic_vector(11-1 downto 0);
   signal rpg          : std_logic_vector(11-1 downto 0);
   signal rpgpb        : std_logic_vector(11-1 downto 0);
   signal Y_tmp        : std_logic_vector( 8-1 downto 0);

begin

   r   <= "000" & rgb(23 downto 16)     ;
   g   <=   "0" & rgb(15 downto  8)&"00";
   b   <=  "00" & rgb( 7 downto  0)& "0";
   rpg <= r+g;

   rpgpb <= rpg+b;
   
   process(clk)
   begin
      if (clk'event and clk='1')
         then Y_tmp <= rpgpb(10 downto 6) & "000";
         else Y_tmp <= Y_tmp;
      end if;
   end process;

    Y <= Y_tmp;

   controls <=  blank_in & VSync_in & HSync_in;
 
   process(clk)
   begin
      if (clk'event and clk='1')
         then controls_reg <= controls;
         else controls_reg <= controls_reg;
      end if;
   end process;

   HSync_out <= controls_reg(0);
   VSync_out <= controls_reg(1);
   blank_out <= controls_reg(2);
   
end a;