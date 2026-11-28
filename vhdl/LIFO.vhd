library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

entity LIFO is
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
end entity;

architecture a of LIFO is
   
   type ttab is array (0 to 2**M-1) of std_logic_vector(N-1 downto 0);

   signal tab          : ttab;
   signal data_out_tmp : std_logic_vector(N-1 downto 0);
   signal address_tmp  : std_logic_vector(M   downto 0);
   signal address      : std_logic_vector(M-1 downto 0);
   signal tmp          : std_logic_vector(M-1 downto 0);
   signal enable_tmp   : std_logic_vector(1344-1 downto 0);
   
begin

   process(reset,clk)
   begin
      if (reset='1')
         then address_tmp <= (others=>'0');
         else if (clk'event and clk='1')
                 then if ((enable_in='1') or (enable_tmp(1344-1)='1'))
                         then address_tmp <= address_tmp+1;
                         else address_tmp <= address_tmp;
                      end if;
                 else address_tmp <= address_tmp;
              end if;
      end if;                 
   end process;

   tmp     <= (others=>address_tmp(M));
   address <= tmp xor address_tmp(M-1 downto 0);

   process(clk)
   begin
      if (clk'event and clk='1')
         then if (enable_in='1')
                 then tab(conv_integer(address)) <= data_in;
                 else tab(conv_integer(address)) <= tab(conv_integer(address));
              end if;
         --else tab(conv_integer(address)) <= tab(conv_integer(address));
      end if;                 
   end process;

   data_out_tmp <= tab(conv_integer(address));
   
   data_out <= data_out_tmp;


   process(reset,clk)
   begin
      if (reset='1')
         then enable_tmp <= (others=>'0');
         else if (clk'event and clk='1')
                 then enable_tmp <= enable_tmp(1344-2 downto 0) & enable_in;
                 else enable_tmp <= enable_tmp;
              end if;
      end if;
   end process;
   
   enable_out <= enable_tmp(1344-1);
  
   -- enable_out <= enable_in;
   
end a;