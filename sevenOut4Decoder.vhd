--------------------------------------------------------------------
--! \file sevenOut4Decoder.vhd
--! \date see top of 'Version History'
--! \brief 7 segment decoder with dot-driver and extended characters
--! \author Remko Welling (WLGRW) remko.welling@han.nl
--! \copyright HAN-AEA-ESE 
--!
--! \todo Students that submit this code have to complete their details:
--!
--! -Student 1 name : Irene Bernalte
--! -Student 1 studentnumber: 2183824
--! -Student 1 email address: i.bernaltemartinez@student.han.nl
--!
--! -Student 2 name : Haiqa Noonari
--! -Student 2 studentnumber: 2189932
--! -Student 2 email address: haiqanoonari@student.han.nl
--!
--!
--! Version History:
--! ----------------
--!
--! Nr:    |Date:      |Author: |Remarks:
--! -------|-----------|--------|-----------------------------------
--! 001    |20-11-2026 |IB      |Inital version
--! 002    |28-3-20159 |WLGRW   |Modification to set dot in display
--! 003    |17-10-2019 |WLGRW   |Updated for use in LOGCIR labs
--! 004    |22-12-2019 |WLGRW   |added constants for all numbers and signs
--! 005    |25-11-2020 |WLGRW   |Updated for H-EHE-SOC class
--!
--! \todo Add revsion history when executing these assignments.
--!
--! 
--! 
--! \verbatim
--! 
--! Figure 1: Layout DE10-Lite
--!                                                           +--+
--! DE10-Lite KEY, SW, LED, and HEX layout                    |##| <= KEY0
--!                                                           +--+
--!                                                           |##| <= KEY1
--!                                                           +--+
--!
--!                                      9 8 7 6 5 4 3 2 1 0  <- Number
--!                                     +-+-+-+-+-+-+-+-+-+-+
--! 7-segment displays (HEX)            | | | | | | | | | | | <= Leds (LEDR)
--! +---+---+---+---+---+---+           +-+-+-+-+-+-+-+-+-+-+
--! |   |   |   |   |   |   |                     
--! |   |   |   |   |   |   |           +-+-+-+-+-+-+-+-+-+-+
--! |   |   |   |   |   |   |           | | | | | | | | | | |
--! |   |   |   |   |   |   |           +-+-+-+-+-+-+-+-+-+-+
--! |   |   |   |   |   |   |           |#|#|#|#|#|#|#|#|#|#| <= Switch (SW)
--! +---+---+---+---+---+---+           +-+-+-+-+-+-+-+-+-+-+
--!   5   4   3   2   1   0              9 8 7 6 5 4 3 2 1 0  <- Number
--!
--! \endverbatim
--!
--! Design:
--! -------
--! Figure 2 presents the input-output diagram of the 7 out of 4 decoder.
--! 
--! \verbatim
--!
--! Figure 2: Input-output diagram of the display driver.
--! 
--!              +---------+
--!          4   |         |
--! input ---/---|         |
--!              |         |   7
--! dot   -------|         |---/--- display
--!              |         |
--! ctrl  -------|         |
--!              |         |
--!              +---------+
--! 
--! \endverbatim
--!
--! Function 1:
--! -----------
--! With this function Switches 0 to 3 are used as input and will
--! be connected to port "input". Switch 4 is used to switch the 
--! "dot" in the HEX display on and off. 
--! HEX0 is used to display the input values and is connected to 
--! port "display". See figure 3:
--!
--! \verbatim
--! 
--! Figure 3: GUI for function 1 on DE10-Lite
--! 
--! 7-segment displays (HEX)
--! +---+---+---+---+---+---+
--! |   |   |   |   |   |ZZZ|
--! |   |   |   |   |   |ZZZ|           +-+-+-+-+-+-+-+-+-+-+
--! |   |   |   |   |   |ZZZ|           | | | | | | | | | | |
--! |   |   |   |   |   |ZZZ|           +-+-+-+-+-+-+-+-+-+-+
--! |   |   |   |   |   |ZZZ|           | | | | | |Y|X|X|X|X| <= Switch (SW)
--! +---+---+---+---+---+---+           +-+-+-+-+-+-+-+-+-+-+
--!                       0                        4 3 2 1 0  <- Number
--! X = port "input"
--! Y = port "dot"
--! Z = port "display"
--!
--! \endverbatim
--!
------------------------------------------------------------------------------
LIBRARY ieee;
USE ieee.std_logic_1164.all;
------------------------------------------------------------------------------
ENTITY sevenOut4Decoder IS

   -- Constants to enhance readability of the VHDL code:
   -- Segment order: (0 to 6) -> 0=top, 1=top-right, 2=bot-right, 3=bot, 4=bot-left, 5=top-left, 6=mid
   -- Active-low logic: '0' = LED ON, '1' = LED OFF
   GENERIC (
      CONSTANT VALUE0 : std_logic_vector(0 TO 6) := "0000001"; -- 0
      CONSTANT VALUE1 : std_logic_vector(0 TO 6) := "1001111"; -- 1
      CONSTANT VALUE2 : std_logic_vector(0 TO 6) := "0010010"; -- 2
      CONSTANT VALUE3 : std_logic_vector(0 TO 6) := "0000110"; -- 3
      CONSTANT VALUE4 : std_logic_vector(0 TO 6) := "1001100"; -- 4
      CONSTANT VALUE5 : std_logic_vector(0 TO 6) := "0100100"; -- 5
      CONSTANT VALUE6 : std_logic_vector(0 TO 6) := "0100000"; -- 6
      CONSTANT VALUE7 : std_logic_vector(0 TO 6) := "0001111"; -- 7
      CONSTANT VALUE8 : std_logic_vector(0 TO 6) := "0000000"; -- 8
      CONSTANT VALUE9 : std_logic_vector(0 TO 6) := "0000100"; -- 9
      CONSTANT A10    : std_logic_vector(0 TO 6) := "0001000"; -- A
      CONSTANT B11    : std_logic_vector(0 TO 6) := "1100000"; -- B
      CONSTANT C12    : std_logic_vector(0 TO 6) := "0110001"; -- C
      CONSTANT D13    : std_logic_vector(0 TO 6) := "0111101"; -- D
      CONSTANT E14    : std_logic_vector(0 TO 6) := "1001111"; -- E
      CONSTANT F15    : std_logic_vector(0 TO 6) := "1000111"; -- F
      CONSTANT PLUS   : std_logic_vector(0 TO 6) := "1001110"; -- (+)
      CONSTANT MINUS  : std_logic_vector(0 TO 6) := "1111110"; -- (-) middle segment only
      CONSTANT OFF    : std_logic_vector(0 TO 6) := "1111111"  -- all segments off (last one has no ';')
   );

   --! These constants are used to make the VHDL code more readable.
   --! Beacuse we will create both numbers and alphanumeric characters in the 
   --! display the caharacters are defined as CONSTANTS in the GENERIC part of the
   --! entity. This will simplify maintaining the code because CONSTANTs can be 
   --! defined once and reused many times.
   --! 
   --! The following constants are defined to generate alle required characters.
   --! Each led in the HEX_display has been given a number for the purpose of 
   --! identification. See figure 2.
   --!
   --! \verbatim
   --!
   --! Figure 2: 7-segments lay-out:
   --! 
   --!  -0-
   --! |   |
   --! 5   1
   --! |   |
   --!  -6-
   --! |   |
   --! 4   2
   --! |   |
   --!  -3- 7 (dot)
   --! 
   --! \endverbatim
   --!
   --! All LEDs are grouped in a STD_LOGIC_VECTOR where the index number is
   --! equal to the LED number. 
   --!
   --! Because the LEDs are contolled using inverted-logic we have to apply a
   --! '1' to switch the LED off. 

   PORT (
      input   : IN  STD_LOGIC_VECTOR(3 DOWNTO 0); --! 4-bit binary input
      dot     : IN  STD_LOGIC;                    --! Single line to control dot
      ctrl    : IN  STD_LOGIC;                    --! Control bit to access special functions
      display : OUT STD_LOGIC_VECTOR(0 TO 7)      --! 7-signals to control leds in HEX-display
   );

END ENTITY sevenOut4Decoder;
------------------------------------------------------------------------------
ARCHITECTURE implementation OF sevenOut4Decoder IS

   SIGNAL REGULARSIG  : STD_LOGIC_VECTOR(0 TO 6); -- multiplexer 1: receives 0-9 and A-F
   SIGNAL EXTENDEDSIG : STD_LOGIC_VECTOR(0 TO 6); -- multiplexer 2: receives special characters (+, -, off)

BEGIN

   -- Step 1: Connect port "dot" to the dot-segment in the HEX display.
   -- Dot is controlled independently from main decoder (active-low: '1' on switch turns dot '0' ON)
   
   display(7) <= NOT dot;

   -- Step 2: Implement here the multiplexer that will present the normal characters.
   -- 7-segment display mapping (indices 0-7 for segments 0-6 and dot)
   WITH input SELECT
      REGULARSIG <= VALUE0 WHEN "0000",
                    VALUE1 WHEN "0001",
                    VALUE2 WHEN "0010",
                    VALUE3 WHEN "0011",
                    VALUE4 WHEN "0100",
                    VALUE5 WHEN "0101",
                    VALUE6 WHEN "0110",
                    VALUE7 WHEN "0111",
                    VALUE8 WHEN "1000",
                    VALUE9 WHEN "1001",
                    A10    WHEN "1010",
                    B11    WHEN "1011",
                    C12    WHEN "1100",
                    NOT D13    WHEN "1101",
                    NOT E14    WHEN "1110",
                    NOT F15    WHEN "1111",
                    OFF    WHEN OTHERS;

   -- Step 3: Implement here the multiplexer that will present the extended characters.
  WITH input SELECT
      EXTENDEDSIG <= VALUE1 WHEN "0001",
                  MINUS  WHEN "0010",
                  PLUS   WHEN "0011",
                  OFF    WHEN OTHERS;

   -- Step 4: Implement here the selector of the normal characters and the 
   -- extended characters using the ctrl signal.
   display(0 TO 6) <= REGULARSIG WHEN ctrl = '0' ELSE EXTENDEDSIG;

END ARCHITECTURE implementation;
------------------------------------------------------------------------------
