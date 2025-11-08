library ieee;
use ieee.std_logic_1164.all;

PACKAGE MORSE_PACKAGE IS 
	 component REG is								--Definindo Componente para Registradores
    PORT (
      D: IN STD_LOGIC_VECTOR(7 DOWNTO 0);
      R_in, Resetn, Clock: IN STD_LOGIC;
		R1: OUT STD_LOGIC_VECTOR(7 DOWNTO 0)
    );
  end component;
  
  	component buff_tri is								--Definindo Componente para Buffers-Tri_State
	port(
			entrada : IN std_logic_vector(7 downto 0);
			En: IN STD_LOGIC;
			saida : out std_logic_vector(7 downto 0));
  end component;
  
  COMPONENT D_1TO8 IS	
  PORT ( ENTRADA : IN STD_LOGIC; 		
			 ENABLE : IN STD_LOGIC;		
			 SAIDA : OUT STD_LOGIC_VECTOR(7 DOWNTO 0));
  END COMPONENT;
  
  COMPONENT D_2TO8 IS	
  PORT ( ENTRADA : IN STD_LOGIC_VECTOR(1 DOWNTO 0) ;		
			 ENABLE : IN STD_LOGIC;		
			 SAIDA : OUT STD_LOGIC_VECTOR(7 DOWNTO 0));
  END COMPONENT;
  
   COMPONENT D_3TO8 IS	
  PORT ( ENTRADA : IN STD_LOGIC_VECTOR(2 DOWNTO 0) ;		
			 ENABLE : IN STD_LOGIC;		
			 SAIDA : OUT STD_LOGIC_VECTOR(7 DOWNTO 0));
  END COMPONENT;
  
   COMPONENT D_4TO8 IS	
  PORT ( ENTRADA : IN STD_LOGIC_VECTOR(3 DOWNTO 0) ;		
			 ENABLE : IN STD_LOGIC;		
			 SAIDA : OUT STD_LOGIC_VECTOR(7 DOWNTO 0));
  END COMPONENT;
 END PACKAGE;
	