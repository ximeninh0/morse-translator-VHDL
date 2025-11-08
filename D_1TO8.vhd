LIBRARY ieee ;
USE ieee.std_logic_1164.all ;
ENTITY D_1TO8 IS
	PORT ( ENTRADA : IN STD_LOGIC ;		--Entrada de Dados no Registrador
			 ENABLE : IN STD_LOGIC;			--Enable, Clock e reset
			 SAIDA : OUT STD_LOGIC_VECTOR(7 DOWNTO 0));	-- Saída dos dados
END D_1TO8 ;

ARCHITECTURE Behavior OF D_1TO8 IS
SIGNAL CDG : STD_LOGIC_VECTOR(1 DOWNTO 0);
BEGIN
				CDG <= ENABLE & ENTRADA;
				WITH CDG SELECT
					SAIDA <= "01000101" WHEN "10",
					"01010100" WHEN "11",
					"00000000" WHEN OTHERS;
					

END Behavior ;
