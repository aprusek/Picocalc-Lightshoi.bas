Change the lines with the following commands to match your Light Bar:

CONST LEDCOUNT = 8
                 ^
Number of LEDs
          

DEVICE WS2812 s, GP28, LEDCOUNT, b%()
              ^
              
O = original WS2812
B = WS2812B
S = SK6812
W = SK6812W (RGBW)
            
