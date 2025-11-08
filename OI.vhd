library ieee;
use ieee.std_logic_1164.all;
USE ieee.STD_LOGIC_unsigned.ALL;
USE work.MORSE_PACKAGE.all;

entity main is
  port(
    SW: in std_logic_vector(17 downto 0);
	 KEY : IN STD_LOGIC_VECTOR (3 DOWNTO 0);
	 Clock_50 : in std_logic;
    Done: out std_logic;
	 Hex0 : out std_logic_vector(0 to 6);	 
	 Hex1 : out std_logic_vector(0 to 6);
	 Hex2 : out std_logic_vector(0 to 6);
	 Hex3 : out std_logic_vector(0 to 6);

	 LEDR : OUT STD_LOGIC_vector(17 downto 0);
	 LEDG : OUT STD_LOGIC_VECTOR (8 DOWNTO 0);
	 LCD_DATA : out STD_LOGIC_VECTOR(7 DOWNTO 0);
	 LCD_RW : OUT STD_LOGIC;
	 LCD_EN : OUT STD_LOGIC;
	 LCD_RS: OUT STD_LOGIC
  );
end entity main;

architecture bhv of main is
TYPE state_type IS (IDLE_CLEAR1, IDLE_CLEAR2, IDLE, MAIN_MORSE,PONTO1,PONTO2,TRACO,SOMA_CONT,GUARDA_VALOR, TRAVA_SINAL,
						  HABILITAR_DECODER,DESABILITAR_DECODER,SHOW_LETTER,SHOW_LETTER_EN,SHOW_LETTER_RETURN,TRAVA_BACK,BACK_STATE, SPACE, 
						  SHIFT, SHIFT2, SHIFT_EN, SHIFT2_EN); 												--Todos estados utilizados
SIGNAL ESTADO : State_type := IDLE_CLEAR1;
															-- Sinal estado (começa em IDLE_CLEAR1)
SIGNAL PONTO_TRACO, SINAL_MORSE,CONFIRMA,ATIVAR,RESET,BACKSPACE : STD_LOGIC;			-- Sinais de travamento de estado
SIGNAL REG_DATA_IN,REG_DATA_OUT : STD_LOGIC_VECTOR(7 DOWNTO 0);
SIGNAL R_IN,R_OUT,D1_EN,D2_EN,D3_EN,D4_EN : STD_LOGIC;
SIGNAL D1_DATA_OUT,D2_DATA_OUT,D3_DATA_OUT,D4_DATA_OUT : STD_LOGIC_VECTOR(7 DOWNTO 0);
SIGNAL D1_OUT,D2_OUT,D3_OUT,D4_OUT : STD_LOGIC;

CONSTANT max: INTEGER := 5000000;																			-- Ciclo do clock (é ajustável)
CONSTANT half: INTEGER := max/2;						-- Meio Ciclo
SIGNAL clockticks: INTEGER RANGE 0 TO max;		-- Conta cada ciclo do clock de entrada
SIGNAL clock: STD_LOGIC;								-- Clock instanciado

SUBTYPE ascii IS STD_LOGIC_VECTOR(7 DOWNTO 0);	-- Este subtipo representa cada código inserido num array que será varrido pelo contador
TYPE init IS ARRAY (1 TO 4) OF ascii;				-- Códigos de iniciação no display
CONSTANT CDG_iniciacao : init:= (x"06",x"0E",x"38",x"01");		-- Códigos para iniciar a placa
SIGNAL CODIGO_MORSE,PASSOU : STD_LOGIC_VECTOR(1 TO 4):= "0000";
SIGNAL conteiro: INTEGER:=1;							-- Contador que varre as instruções que vâo para o LCD_DATA
SIGNAL BUSS : STD_LOGIC_VECTOR(7 DOWNTO 0);
BEGIN

		
		LEDR(17) <= NOT LCD_RW;
		LEDR(16) <= NOT LCD_EN;
		LEDR(15) <= NOT LCD_RS;
		LEDR(3) <= PASSOU(1);
		LEDR(2) <= PASSOU(2);
		LEDR(1) <= PASSOU(3);
		LEDR(0) <= PASSOU(4);

		ATIVAR <= SW(0);

		BACKSPACE <= NOT KEY(1);
		SINAL_MORSE <= NOT KEY(3);
		RESET <= KEY(0);
		CONFIRMA <= NOT KEY(2);

REGISTRADOR_instance : REG PORT MAP (BUSS,R_IN,RESET,clock,REG_DATA_OUT);
BUFFER_TRI_STATE_REG_instance : buff_tri PORT MAP (REG_DATA_OUT,R_OUT,BUSS);
BUFFER_TRI_STATE_D1_instance : buff_tri PORT MAP (D1_DATA_OUT,D1_OUT,BUSS);
BUFFER_TRI_STATE_D2_instance : buff_tri PORT MAP (D2_DATA_OUT,D2_OUT,BUSS);
BUFFER_TRI_STATE_D3_instance : buff_tri PORT MAP (D3_DATA_OUT,D3_OUT,BUSS);
BUFFER_TRI_STATE_D4_instance : buff_tri PORT MAP (D4_DATA_OUT,D4_OUT,BUSS);

DECODER_1TO8_instance : D_1TO8 PORT MAP (CODIGO_MORSE(1), D1_EN, D1_DATA_OUT);
DECODER_2TO8_instance : D_2TO8 PORT MAP (CODIGO_MORSE(1 TO 2), D2_EN, D2_DATA_OUT);
DECODER_3TO8_instance : D_3TO8 PORT MAP (CODIGO_MORSE(1 TO 3), D3_EN, D3_DATA_OUT);
DECODER_4TO8_instance : D_4TO8 PORT MAP (CODIGO_MORSE(1 TO 4), D4_EN, D4_DATA_OUT);

PROCESS (clock,RESET)
BEGIN
	IF RESET = '0' THEN
	ESTADO <= IDLE_CLEAR1;

	ELSIF (clock'EVENT AND clock = '1') THEN
	CASE ESTADO IS
		WHEN IDLE_CLEAR1 =>
			LCD_DATA <= CDG_iniciacao(conteiro);
			LCD_EN <= '1';
			LCD_RW <= '0';
			LCD_RS <= '0';
			D2_EN <= '0'; D2_OUT <= '0';
			D3_EN <= '0'; D3_OUT <= '0';
			D4_EN <= '0'; D4_OUT <= '0';
			R_IN <='0';     R_OUT <= '0';
			PASSOU <= "0000";
		ESTADO <= IDLE_CLEAR2;
		
		WHEN IDLE_CLEAR2 =>
			LCD_EN <= '0';
			LCD_RW <= '0';
			LCD_RS <= '0';
				
			conteiro <= conteiro + 1;
			
			IF conteiro < 4 THEN ESTADO <= IDLE_CLEAR1;
			ELSE ESTADO <= IDLE;
		END IF;
		
		WHEN IDLE =>
			LCD_EN <= '1';
			LCD_RW <= '0';
			LCD_RS <= '0';
			
			PASSOU(conteiro) <= '0';
		
			conteiro <= 1;
			IF ATIVAR = '1' THEN ESTADO <= MAIN_MORSE;
				ELSIF BACKSPACE = '1' THEN ESTADO <= BACK_STATE;
			ELSE ESTADO <= IDLE;
			END IF;
		
		
		WHEN MAIN_MORSE =>
			PASSOU(conteiro) <= '1';
			IF SINAL_MORSE = '1' THEN ESTADO <= PONTO1;
				ELSIF CONFIRMA = '1' THEN ESTADO <= HABILITAR_DECODER;
					ELSIF ATIVAR = '0' THEN ESTADO <= IDLE;
			ELSE ESTADO <= MAIN_MORSE;
			END IF;
		
		WHEN PONTO1 =>
			PASSOU(conteiro) <= '0';

			PONTO_TRACO <= '0';
			IF SINAL_MORSE = '0' THEN ESTADO <= GUARDA_VALOR;
			ELSE ESTADO <= PONTO2;
			END IF;

		WHEN PONTO2=>
			PASSOU(conteiro) <= '1';

			PONTO_TRACO <= '0';
			IF SINAL_MORSE = '0' THEN ESTADO <= GUARDA_VALOR;
			ELSE ESTADO <= TRACO;
			END IF;
		
		WHEN TRACO =>
			PASSOU(conteiro) <= '0';

			PONTO_TRACO <= '1';
		ESTADO <= TRAVA_SINAL;
			
		WHEN TRAVA_SINAL =>
			PASSOU(conteiro) <= '1';
			
			IF SINAL_MORSE = '0' THEN ESTADO <= GUARDA_VALOR;
			ELSE ESTADO <= TRAVA_SINAL;
			END IF;
		WHEN GUARDA_VALOR =>
			CODIGO_MORSE(conteiro) <= PONTO_TRACO;
			ESTADO <= SOMA_CONT;
		
		WHEN SOMA_CONT =>
			PASSOU(conteiro)<= CODIGO_MORSE(conteiro);
			
			conteiro <= conteiro + 1;
			ESTADO <= MAIN_MORSE;
		
		WHEN HABILITAR_DECODER =>
			R_IN <= '1';
			PASSOU <= "0000";
			IF conteiro = 2 THEN
			  D1_EN <= '1';
			  D1_OUT <= '1';

			  D3_EN <= '0';
			  D3_OUT <= '0';
			  D4_EN <= '0';
			  D4_OUT <= '0';
			  
			ELSIF conteiro = 3 THEN
			  D2_EN <= '1';
			  D2_OUT <= '1';

			  D3_EN <= '0';
			  D3_OUT <= '0';
			  D4_EN <= '0';
			  D4_OUT <= '0';
			ELSIF conteiro = 4 THEN
			  D3_EN <= '1';
			  D3_OUT <= '1';

			  D2_EN <= '0';
			  D2_OUT <= '0';
			  D4_EN <= '0';
			  D4_OUT <= '0';
			ELSIF conteiro = 5 THEN
			  D4_EN <= '1';
			  D4_OUT <= '1';
			  D2_EN <= '0';
			  D2_OUT <= '0';
			  D3_EN <= '0';
			  D3_OUT <= '0';
			END IF;
		ESTADO <= DESABILITAR_DECODER;
		
		WHEN DESABILITAR_DECODER =>
			conteiro <= 1;

			D1_EN <= '0'; D1_OUT <= '0';
			D2_EN <= '0'; D2_OUT <= '0';
			D3_EN <= '0'; D3_OUT <= '0';
			D4_EN <= '0'; D4_OUT <= '0';
			R_IN <= '0';

		ESTADO <= SHOW_LETTER;
		
		WHEN SHOW_LETTER =>
			LCD_EN <= '1';
			LCD_RW <= '0';
			LCD_RS <= '1';
			LCD_DATA <= REG_DATA_OUT;
			
		ESTADO <= SHOW_LETTER_EN;
		
		WHEN SHOW_LETTER_EN =>
			LCD_EN <= '0';
			LCD_RW <= '0';
			LCD_RS <= '1';
		
		ESTADO <= SHOW_LETTER_RETURN;
		
		WHEN SHOW_LETTER_RETURN =>
			LCD_EN <= '1';
			LCD_RW <= '0';
			LCD_RS <= '0';
		ESTADO <= MAIN_MORSE;
		
		
		
		WHEN BACK_STATE =>
			LCD_RS <= '1';
			LCD_DATA <= "00100000";
		ESTADO <= SPACE;
		
		WHEN SPACE =>
				LCD_EN <= '0';
				LCD_RW <= '0';
				LCD_RS <= '1';
		ESTADO <= SHIFT;
		
		WHEN SHIFT =>
				LCD_DATA <= "00010000";
				LCD_EN <= '1';
				LCD_RW <= '0';
				LCD_RS <= '0';
		ESTADO <= SHIFT_EN;
		
		WHEN SHIFT_EN =>
				LCD_EN <= '0';
				LCD_RW <= '0';
				LCD_RS <= '0';
		ESTADO <= SHIFT2;
		
		WHEN SHIFT2 =>
				LCD_EN <= '1';
				LCD_RW <= '0';
				LCD_RS <= '0';
		ESTADO <= SHIFT2_EN;
		
		WHEN SHIFT2_EN =>
				LCD_EN <= '0';
				LCD_RW <= '0';
				LCD_RS <= '0';
		ESTADO <= TRAVA_BACK;
		
		WHEN TRAVA_BACK =>
		IF BACKSPACE ='0' THEN ESTADO<= IDLE;
		ELSE ESTADO <= TRAVA_BACK;
		END IF;
		
		END CASE;
	END IF;
END PROCESS;
															
  			  	with REG_DATA_OUT(3 DOWNTO 0) select
					HEX0 <= "0000001" when "0000",
					"1001111" when "0001",
					"0010010" when "0010",
					"0000110" when "0011",
					"1001100" when "0100",
					"0100100" when "0101",
					"0100000" when "0110",
					"0001111" when "0111",
					"0000000" when "1000",
					"0000100" when "1001",
					"0001000" when "1010",
					"1100000" when "1011",
					"0110001" when "1100",
					"1000010" when "1101",
					"0110000" when "1110",
					"0111000" when "1111",
					"1111111" when others;
					
  			  	with REG_DATA_OUT(7 DOWNTO 4) select
					HEX1 <= "0000001" when "0000",
					"1001111" when "0001",
					"0010010" when "0010",
					"0000110" when "0011",
					"1001100" when "0100",
					"0100100" when "0101",
					"0100000" when "0110",
					"0001111" when "0111",
					"0000000" when "1000",
					"0000100" when "1001",
					"0001000" when "1010",
					"1100000" when "1011",
					"0110001" when "1100",
					"1000010" when "1101",
					"0110000" when "1110",
					"0111000" when "1111",
					"1111111" when others;
					
				with conteiro select
					HEX2 <= "0000001" when 0,
					"1001111" when 1,
					"0010010" when 2,
					"0000110" when 3,
					"1001100" when 4,
					"0100100" when 5,
					"0100000" when 6,
					"0001111" when 7,
					"0000000" when 8,
					"0000100" when 9,
					"0001000" when 10,
					"1100000" when 11,
					"0110001" when 12,
					"1000010" when 13,
					"0110000" when 14,
					"0111000" when 15,
					"1111111" when others;

					
    ClockDivide: PROCESS
            BEGIN
            WAIT UNTIL CLOCK_50'EVENT and CLOCK_50 = '1';
            IF clockticks < max THEN
                clockticks <= clockticks + 1;
            ELSE
                clockticks <= 0;
            END IF;
            IF clockticks < half THEN
                clock <= '0';
            ELSE
                clock <= '1';
            END IF;
        END PROCESS;
end bhv;