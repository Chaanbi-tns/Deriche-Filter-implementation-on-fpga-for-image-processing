library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_signed.all;

library work;
use work.pack.all;

entity cellule2 is
    generic (
       N : integer
    );
    port (
        reset      : in  std_logic;
        clk        : in  std_logic;
        enable_in  : in  std_logic;
        gamma      : in  std_logic_vector(  2 downto 0);
        x          : in  std_logic_vector(N-1 downto 0);
        y          : out std_logic_vector(N-1 downto 0);
        enable_out : out std_logic        
    );
end entity;

architecture a of cellule2 is

   signal enable : std_logic;
   signal yx     : std_logic_vector(N-1 downto 0);

begin
  
   U0 : cellule1
   generic map(
    N => N
   )
   port map(
     reset      => reset,
     clk        => clk,
     enable_in  => enable_in,
     gamma      => gamma,
     x          => x,
     y          => yx,
     enable_out => enable
   );
  
   U1 : cellule1
   generic map(
    N => N
   )
   port map(
     reset      => reset,
     clk        => clk,
     enable_in  => enable,
     gamma      => gamma,
     x          => yx,
     y          => y,
     enable_out => enable_out
   );
    
end a;
