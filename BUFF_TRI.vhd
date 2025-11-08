LIBRARY ieee ;
USE ieee.std_logic_1164.all ;
ENTITY buff_tri IS
	port(
			entrada : IN std_logic_vector(7 downto 0);		-- Entrada do Tri-State
			En : IN STD_LOGIC;										-- Gate
			saida : out std_logic_vector(7 downto 0));		-- Saída do Tri-State
END buff_tri ;

ARCHITECTURE Behavior_buffer OF buff_tri IS
BEGIN
       SAIDA <= ENTRADA WHEN EN ='1' ELSE (OTHERS => 'Z');	-- Apenas passa os dados se o gate permitir

END Behavior_buffer;