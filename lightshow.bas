' Light show with menu and effects
' for Picomite BASIC
CONST LEDCOUNT = 8

' Array for WS2812 RGB values
DIM INTEGER b%(LEDCOUNT - 1)

DIM INTEGER i%, position%, direction%
DIM INTEGER red%, mode%, speed%
DIM STRING k$

' Initialization
direction% = 1
position% = 0
speed% = 100
mode% = 0

' Initialize array
FOR i% = 0 TO LEDCOUNT - 1
  b%(i%) = 0
NEXT i%

' LEDs to a uniform
' Set color value
SUB SetAllLEDs(red%, green%, blue%)
  LOCAL INTEGER i
  FOR i = 0 TO LEDCOUNT - 1
    b%(i) = (red% * &H10000) + (green% * &H100) + blue%
  NEXT i
  DEVICE WS2812 s, GP28, LEDCOUNT, b%()
END SUB

' Larson Scanner Animation
' FIX: Removed space from sub name "Larson Scanner" -> "LarsonScanner"
SUB LarsonScanner
  LOCAL INTEGER i
  DO
    FOR i = 0 TO LEDCOUNT - 1
      red% = (b%(i) >> 16) AND &HFF
      ' FIX: Integer-safe 40% decay instead of red% * 0.4
      red% = (red% * 2) \ 5
      b%(i) = (red% * &H10000)
    NEXT i
    b%(position%) = (255 * &H10000)
    DEVICE WS2812 s, GP28, LEDCOUNT, b%()
    position% = position% + direction%
    IF position% = LEDCOUNT THEN
      position% = LEDCOUNT - 2
      direction% = -1
    END IF
    IF position% < 0 THEN
      position% = 1
      direction% = 1
    END IF
    PAUSE speed%
  LOOP UNTIL INKEY$ <> ""
END SUB

' Static light with dimming
' using the cursor keys
SUB StaticLight(baseR%, baseG%, baseB%)
  LOCAL INTEGER brightness%, r%, g%, b%
  LOCAL STRING k$
  brightness% = 255
  DO
    r% = (baseR% * brightness%) / 255
    g% = (baseG% * brightness%) / 255
    b% = (baseB% * brightness%) / 255
    SetAllLEDs r%, g%, b%
    k$ = INKEY$
    SELECT CASE k$
      CASE CHR$(130)
        brightness% = MIN(brightness% + 15, 255)
      CASE CHR$(131)
        brightness% = MAX(brightness% - 15, 0)
      CASE ELSE
        IF k$ <> "" THEN EXIT DO
    END SELECT
    ' FIX: Break -> Pause
    PAUSE 100
  LOOP
END SUB

' Random solid colors (0 or 255
' per channel) for each LED
SUB RandomColors
  LOCAL INTEGER i, red, green, blue
  LOCAL STRING k$
  DO
    FOR i = 0 TO LEDCOUNT - 1
      red = 255 * (RND > 0.5)
      green = 255 * (RND > 0.5)
      blue = 255 * (RND > 0.5)
      b%(i) = (red * &H10000) + (green * &H100) + blue
    NEXT i
    DEVICE WS2812 s, GP28, LEDCOUNT, b%()
    ' FIX: Break -> Pause
    PAUSE 300
    k$ = INKEY$
    IF k$ <> "" THEN EXIT DO
  LOOP
END SUB

' Binary counter 0-255 on 8 LEDs in green
' (value 127), bit 0 on LED7, repeat.
SUB BinaryCount
  LOCAL INTEGER value%
  LOCAL INTEGER bit%
  ' FIX: Missing space between INTEGER and variable name
  LOCAL INTEGER mask
  LOCAL INTEGER ledIndex%
  LOCAL STRING k$
  DO
    FOR value% = 0 TO 255
      FOR bit% = 0 TO LEDCOUNT - 1
        mask = (value% >> bit%) AND 1
        ledIndex% = (LEDCOUNT - 1) - bit%
        IF mask = 1 THEN
          b%(ledIndex%) = (0 * &H10000) + (31 * &H100) + 0
        ELSE
          b%(ledIndex%) = 0
        END IF
      NEXT bit%
      DEVICE WS2812 s, GP28, LEDCOUNT, b%()
      PAUSE speed%
      k$ = INKEY$
      IF k$ <> "" THEN EXIT SUB
    NEXT value%
  LOOP
END SUB

' Blue wave effect
SUB OceanEffect
  LOCAL INTEGER i%
  LOCAL INTEGER offset%
  LOCAL INTEGER direction%
  LOCAL INTEGER brightness%
  LOCAL SINGLE waveVal

  offset% = 0
  direction% = 1

  DO
    FOR i% = 0 TO LEDCOUNT - 1
      ' Smooth sine wave - in degrees,
      ' converted to radians
      waveVal = SIN(RAD(((i% - (LEDCOUNT \ 2)) + offset%) * 30)) * 15 + 16
      brightness% = INT(waveVal)
      IF brightness% < 0 THEN brightness% = 0
      IF brightness% > 31 THEN brightness% = 31

      ' Set blue tone accordingly
      b%(i%) = (0 * &H10000) + (0 * &H100) + (brightness% * 8)
    NEXT i%

    ' Send to LEDs
    DEVICE WS2812 s, GP28, LEDCOUNT, b%()
    PAUSE speed%

    ' Move wave
    offset% = offset% + direction%
    IF offset% MOD 8 = 0 THEN direction% = -direction%

    IF INKEY$ <> "" THEN EXIT SUB
  LOOP
END SUB

' Close Encounters with the Third Kind (Attempt at Communication)
' FIX: Removed space from sub name "Communication Effect" -> "CommunicationEffect"
SUB CommunicationEffect
  LOCAL INTEGER brightness%, brightnessStep%, i%
  LOCAL INTEGER r%, g%, bValue%, mixColor%
  LOCAL INTEGER ledIndexPair%, freq%
  LOCAL STRING k$

  brightnessStep% = 32

  DO
    ' Random LED pair: 0, 2, 4 or 6
    ledIndexPair% = 2 * INT(RND * (LEDCOUNT \ 2))
    IF ledIndexPair% > LEDCOUNT - 2 THEN ledIndexPair% = LEDCOUNT - 2

    ' Random strong color (at least one channel <> 0)
    DO
      r% = 255 * (RND > 0.5)
      g% = 255 * (RND > 0.5)
      bValue% = 255 * (RND > 0.5)
    LOOP UNTIL r% + g% + bValue% > 0

    ' Color value to audio frequency
    freq% = 200 + ((r% + g% + bValue%) / 3)
    ' Play Tone freq%, freq%

    ' Dim up
    FOR brightness% = 0 TO 255 STEP brightnessStep%
      FOR i% = 0 TO LEDCOUNT - 1
        b%(i%) = 0
      NEXT i%

      mixColor% = ((r% * brightness%) / 255) * &H10000
      mixColor% = mixColor% + ((g% * brightness%) / 255) * &H100
      mixColor% = mixColor% + (bValue% * brightness%) / 255

      b%(ledIndexPair%) = mixColor%
      b%(ledIndexPair% + 1) = mixColor%

      DEVICE WS2812 s, GP28, LEDCOUNT, b%()
      PAUSE speed%
      IF INKEY$ <> "" THEN EXIT SUB
    NEXT brightness%

    ' Dim down
    FOR brightness% = 255 TO 0 STEP -brightnessStep%
      FOR i% = 0 TO LEDCOUNT - 1
        b%(i%) = 0
      NEXT i%

      mixColor% = ((r% * brightness%) / 255) * &H10000
      mixColor% = mixColor% + ((g% * brightness%) / 255) * &H100
      mixColor% = mixColor% + (bValue% * brightness%) / 255

      b%(ledIndexPair%) = mixColor%
      b%(ledIndexPair% + 1) = mixColor%

      DEVICE WS2812 s, GP28, LEDCOUNT, b%()
      PAUSE speed%
      IF INKEY$ <> "" THEN EXIT SUB
    NEXT brightness%
  LOOP
END SUB


' Main menu and flow control
DO
  CLS
  PRINT "Light Show"
  PRINT "----------"
  PRINT "Current speed: "; speed%; " ms"
  PRINT
  PRINT "1. Change speed"
  PRINT "2. White Light"
  PRINT "3. Yellow Light"
  PRINT "4. Random Colors"
  PRINT "5. Larson Scanner (Red)"
  PRINT "6. Binary Counter (Green)"
  PRINT "7. Sound of the Sea (Blue)"
  PRINT "8. Communication Effect"
  PRINT "9. All LEDs Off"
  PRINT "0. Exit"
  PRINT
  PRINT "Select with key 0-9..."

  DO
    k$ = INKEY$
  LOOP UNTIL k$ <> ""

  SELECT CASE k$
    CASE "1"
      PRINT "New speed (ms, e.g. 10-1000):"
      INPUT speed%
      IF speed% < 10 THEN
        speed% = 10
      END IF
      IF speed% > 1000 THEN
        speed% = 1000
      END IF
      PRINT "Speed set to "; speed%; " ms."
      ' FIX: Break -> Pause
      PAUSE 1000
    CASE "2"
      DO WHILE INKEY$ <> "" : LOOP
      StaticLight 255, 255, 255
    CASE "3"
      DO WHILE INKEY$ <> "" : LOOP
      StaticLight 255, 127, 0
    CASE "4"
      DO WHILE INKEY$ <> "" : LOOP
      RandomColors
    CASE "5"
      DO WHILE INKEY$ <> "" : LOOP
      LarsonScanner
    CASE "6"
      DO WHILE INKEY$ <> "" : LOOP
      BinaryCount
    CASE "7"
      DO WHILE INKEY$ <> "" : LOOP
      OceanEffect
    CASE "8"
      DO WHILE INKEY$ <> "" : LOOP
      CommunicationEffect
    CASE "9"
      SetAllLEDs 0, 0, 0
    CASE "0"
      PRINT "End program..."
      SetAllLEDs 0, 0, 0
      EXIT DO
    CASE ELSE
      PRINT "Invalid input!"
      ' FIX: Break -> Pause
      PAUSE 1000
  END SELECT
LOOP

