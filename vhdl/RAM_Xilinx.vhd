library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity RAM_Xilinx is
  PORT (
    clka  : in  std_logic;
    wea   : in  std_logic;
    addra : in  std_logic_vector(15 downto 0);
    dina  : in  std_logic_vector( 7 downto 0);
    douta : out std_logic_vector( 7 downto 0)
  );
end entity;

architecture a of RAM_Xilinx is
   
   type ttab is array (0 to (2**16)-1) of std_logic_vector(8-1 downto 0);
    
   signal tab : ttab;

   attribute ram_style : string;
   attribute ram_style of tab : signal is "block";
   
   signal data_out_tmp : std_logic_vector(8-1 downto 0);
   
begin   
   
   process(clka)
   begin
      if (clka'event and clka='1')
         then if (wea='1')
                 then tab(conv_integer(addra))<=dina;
                 else tab(conv_integer(addra))<= tab(conv_integer(addra));
              end if;
              douta <= tab(conv_integer(addra));
      end if;   
   end process;

end a;
