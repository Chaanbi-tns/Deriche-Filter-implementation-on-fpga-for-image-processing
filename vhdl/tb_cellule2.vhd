library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library work;
use work.pack.all;

entity tb_cellule2 is
    generic (
       N : integer := 8
    );
end entity;

architecture a of tb_cellule2 is

   signal reset     : std_logic;
   signal clk       : std_logic := '1';
   signal enable_in : std_logic := '1';
   signal gamma     : std_logic_vector(2 downto 0);
   signal X         : std_logic_vector(N-1 downto 0);
   signal Y         : std_logic_vector(N-1 downto 0);
   signal enable_out: std_logic;
   
begin

   reset     <= '1', '0' after 170 ns;
   clk       <= not clk  after  50 ns;
   
   process
   begin
      for i in 0 to 7 loop
         gamma <=std_logic_vector(to_unsigned(i     ,3));
         x     <=std_logic_vector(to_unsigned(0     ,N)); enable_in <= '0'; wait for 20 us;
         x     <=std_logic_vector(to_unsigned(0     ,N)); enable_in <= '1'; wait for 80 us;
         x     <=std_logic_vector(to_unsigned(2**N-1,N)); wait for 100 us;
         x     <=std_logic_vector(to_unsigned(0     ,N)); enable_in <= '1'; wait for 80 us;
         x     <=std_logic_vector(to_unsigned(0     ,N)); enable_in <= '0'; wait for 20 us;
      end loop;
   end process;

   DUT : cellule2
   generic map(
      N      => N
   )
   port map(
      reset     => reset,
      clk       => clk,
      enable_in => enable_in,
      gamma     => gamma,
      X         => X,
      Y         => Y,
      enable_out=> enable_out
   );


end a;
