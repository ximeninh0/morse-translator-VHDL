LIBRARY ieee ;
USE ieee.std_logic_1164.all ;
ENTITY REG IS
	PORT ( D : IN STD_LOGIC_VECTOR(7 DOWNTO 0) ;		--Entrada de Dados no Registrador
			 R_in,Resetn, Clock : IN STD_LOGIC;			--Enable, Clock e reset
			 R1 : OUT STD_LOGIC_VECTOR(7 DOWNTO 0) );	-- Saída dos dados
END REG ;

ARCHITECTURE Behavior OF REG IS
BEGIN
	PROCESS ( Resetn, Clock,R_in)
		BEGIN
		
		IF (Clock'EVENT AND Clock = '1') THEN		-- O registrador armazena sempre que estiver na subida do clock e com o portão ativo (Enable)
			IF Resetn = '0' THEN
				R1 <= (OTHERS => '0') ;
				
			ELSIF (R_in = '1') THEN
				R1 <= D ;
				
				
			END IF ;
		END IF;
	END PROCESS ;
END Behavior ;
