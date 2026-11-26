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
--! Nr: |Date: |Author: |Remarks:
--! -------|-----------|--------|-----------------------------------
--! 001 |20-11-2026 |IB |Inital version
--! 002 |28-3-20159 |WLGRW |Modification to set dot in display
--! 003 |17-10-2019 |WLGRW |Updated for use in LOGCIR labs
--! 004 |22-12-2019 |WLGRW |added constants for all numbers and signs
--! 005 |25-11-2020 |WLGRW |Updated for H-EHE-SOC class
--!
--! \todo Add revsion history when executing these assignments.
--!
--! 
--! 
--! \verbatim
--! 
--! Figure 1: Layout DE10-Lite
--! +--+
--! DE10-Lite KEY, SW, LED, and HEX layout |##| <= KEY0
--! +--+
--! |##| <= KEY1
--! +--+
--!
--! 9 8 7 6 5 4 3 2 1 0 <- Number
--! +-+-+-+-+-+-+-+-+-+-+
--! 7-segment displays (HEX) | | | | | | | | | | | <= Leds (LEDR)
--! +---+---+---+---+---+---+ +-+-+-+-+-+-+-+-+-+-+
--! | | | | | | | 
--! | | | | | | | +-+-+-+-+-+-+-+-+-+-+
--! | | | | | | | | | | | | | | | | | |
--! | | | | | | | +-+-+-+-+-+-+-+-+-+-+
--! | | | | | | | |#|#|#|#|#|#|#|#|#|#| <= Switch (SW)
--! +---+---+---+---+---+---+ +-+-+-+-+-+-+-+-+-+-+
--! 5 4 3 2 1 0 9 8 7 6 5 4 3 2 1 0 <- Number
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
--! +---------+
--! 4 | |
--! input ---/---| |
--! | | 7
--! dot -------| |---/--- display
--! | |
--! ctrl -------| |
--! | |
--! +---------+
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
--! | | | | | |ZZZ|
--! | | | | | |ZZZ| +-+-+-+-+-+-+-+-+-+-+
--! | | | | | |ZZZ| | | | | | | | | | | |
--! | | | | | |ZZZ| +-+-+-+-+-+-+-+-+-+-+
--! | | | | | |ZZZ| | | | | | |Y|X|X|X|X| <= Switch (SW)
--! +---+---+---+---+---+---+ +-+-+-+-+-+-+-+-+-+-+
--! 0 4 3 2 1 0 <- Number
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
ENTITY sevenOut4Decoder is


-- Constants to enhance readability of the VHDL code:

GENERIC (

CONSTANT c0: std_logic_vector(0 to 6) := "0000001"; --7 bits of the display from 0 to 6 a bit for each segment without the point
CONSTANT c1: std_logic_vector(0 to 6) := "1001111"; --1 is off 0 is on
CONSTANT c2: std_logic_vector(0 to 6) := "0010010"; --:= means initial value 
CONSTANT c3: std_logic_vector(0 to 6) := "0000110";
CONSTANT c4: std_logic_vector(0 to 6) := "1001100";
CONSTANT c5: std_logic_vector(0 to 6) := "0100100";
CONSTANT c6: std_logic_vector(0 to 6) := "0100000";
CONSTANT c7: std_logic_vector(0 to 6) := "0001111"; -- last one doesnt have ;
CONSTANT c8: std_logic_vector(0 to 6) := "0000000";
CONSTANT c9: std_logic_vector(0 to 6) := "0000100";
CONSTANT PLUS: std_logic_vector(0 to 6) := "1001110"; -- (+)
CONSTANT MINUS: std_logic_vector(0 to 6) := "1111110"; -- (-)
CONSTANT OFF: std_logic_vector(0 to 6) := "1111111"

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
--! -0-
--! | |
--! 5 1
--! | |
--! -6-
--! | |
--! 4 2
--! | |
--! -3- 7 (dot)
--! 
--! \endverbatim
--!
--! All LEDs are grouped in a STD_LOGIC_VECTOR where the index number is
--! equal to the LED number. 
--!
--! Because the LEDs are contolled using inverted-logic we have to apply a
--! '1' to switch the LED off. 

 -- Implement here CONSTANTs
); -- REMOVE this comment when adding a CONSTANT
 
 PORT (
 input : IN STD_LOGIC_VECTOR(3 DOWNTO 0); --! 4-bit binary input
 dot : IN STD_LOGIC; --! Single line to control dot
 ctrl : IN STD_LOGIC; --! Control bit to access special functions
 display : OUT STD_LOGIC_VECTOR(0 TO 7) --! 7-signals to control leds in HEX-display
 );
 
END ENTITY sevenOut4Decoder;
------------------------------------------------------------------------------
ARCHITECTURE implementation OF sevenOut4Decoder IS

SIGNAL REGULARSIG: STD_LOGIC_VECTOR(0 TO 6); --this is multiplexer 1, will receive a number (0,1,2,3,4,5,6,7,8,9)
SIGNAL EXTENDEDSIG: STD_LOGIC_VECTOR(0 TO 6); --this is multiplexer 2, will receive a character (+,-, off)
 
 -- add here signals to your descretion
 
BEGIN

display(7)<= NOT dot;--index of display is 7 so we want it to turn on when 0 that why we add the NOT

 -- Step 1: Connect port "dot" to the dot-segment in the HEX display.
 -- Dot is controlled independently from main decoder

WITH input SELECT 
REGULARSIG <= c0 WHEN "0000",
c1 WHEN "0001",
c2 WHEN "0010",
c3 WHEN "0011",
c4 WHEN "0100",
c5 WHEN "0101",
c6 WHEN "0110",
c7 WHEN "0111",
c8 WHEN "1000",
c9 WHEN "1001",
OFF WHEN OTHERS;

 -- Step 2: Implement here the multiplexer that will present the normal characters.
 -- 7-segment display mapping (indices 0-7 for segments 0-6 and dot)
 
WITH input SELECT
EXTENDEDSIG <= PLUS WHEN "0001",
MINUS WHEN "0010",
OFF WHEN OTHERS;

 -- Step 3: Implement here the multiplexter that will the extended characters.


 -- Step 4: Implement here the selector of the normal characters and the 
 -- extended characters using the ctrl signal.

display (0 to 6)<= REGULARSIG WHEN ctrl = '0' ELSE EXTENDEDSIG;

 -- Also apply the dot control to bit 7
 
 -- Apply dot signal to the appropriate segment

END ARCHITECTURE implementation;
------------------------------------------------------------------------------