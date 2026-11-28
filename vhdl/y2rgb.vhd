library ieee;
use ieee.std_logic_1164.all;

entity y2rgb is
   port (
      y             : in  std_logic_vector( 8-1 downto 0);
      HSync_in      : in  std_logic;
      VSync_in      : in  std_logic;
      blank_in      : in  std_logic;
      rgb           : out std_logic_vector(24-1 downto 0);
      HSync_out     : out std_logic;
      VSync_out     : out std_logic;
      blank_out     : out std_logic
   );
end y2rgb;

architecture a of y2rgb is

   signal controls : std_logic_vector( 3-1 downto 0);

begin

   rgb       <= Y&Y&Y;
   HSync_out <= HSync_in;
   VSync_out <= VSync_in;
   blank_out <= blank_in;
   
end a;