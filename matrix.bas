10 REM ============================================================
11 REM MO5 MATRIX SCREEN SAVER / DIGITAL RAIN EFFECT
12 REM ============================================================
13 REM
14 REM This program creates a Matrix-style "digital rain" animation
15 REM on a Thomson MO5 screen.  The effect is made from 40 vertical
16 REM streams, one per text column.  Each stream has its own:
17 REM   - column number: fixed column on the screen
18 REM   - head row: current top row of the falling stream
19 REM   - speed: number of rows advanced per animation frame
20 REM   - head glyph offset: which custom character starts the stream
21 REM   - length: how many glyphs are visible in that stream
22 REM
23 REM The program uses custom graphic characters DEFGR$(0)..DEFGR$(9)
24 REM rather than ordinary letters.  They are later printed with GR$().
25 REM ============================================================

30 REM Set foreground color 2 on background color 0.
31 REM On the MO5, color numbers depend on the current display mode.
32 REM Here, 0 is used as the dark background, while green/white-like
33 REM colors are used later to imitate glowing computer symbols.
40 COLOR 2,0

50 REM Clear the whole text screen before animation starts.
60 CLS

70 REM Runtime memory setup.  This is kept near the start because BASIC
71 REM programs traditionally reserve memory before defining arrays and
72 REM user graphics.  The exact meaning is MO5 BASIC-specific.
80 CLEAR,,16

90 REM ============================================================
91 REM STREAM STATE ARRAYS
92 REM ============================================================
93 REM The screen is treated as 40 columns wide and 24 rows high.
94 REM This program creates one possible falling stream per column.
95 REM
96 REM Array index STREAM identifies one stream:
97 REM   HEADROW(STREAM)   = current row of the stream head/top
98 REM   COLNUM(STREAM)    = text column where this stream is drawn
99 REM   FALLSPEED(STREAM) = how many rows it moves each frame
100 REM   GLYPHBASE(STREAM) = which custom glyph appears first
101 REM   TRAILSIZE(STREAM) = number of glyphs in the visible stream
102 REM
103 REM Arrays are dimensioned 0..39, giving 40 entries total.
110 DIM HEADROW(39), COLNUM(39), FALLSPEED(39), GLYPHBASE(39), TRAILSIZE(39)

120 REM ============================================================
121 REM CUSTOM MATRIX GLYPHS
122 REM ============================================================
123 REM DEFGR$ defines user graphic characters.  Each glyph is described
124 REM by 8 numbers, one number for each row of an 8x8 bitmap.
125 REM
126 REM For each row, the number is the binary pattern of pixels:
127 REM   0   = 00000000
128 REM   24  = 00011000
129 REM   60  = 00111100
130 REM   126 = 01111110
131 REM   255 = 11111111
132 REM
133 REM Later, PRINT GR$(N) draws the custom glyph number N.
134 REM These symbols are abstract rather than alphabetic, which helps
135 REM the animation feel like a stream of encoded data.
140 DEFGR$(0)=24,24,60,126,24,24,36,66
150 DEFGR$(1)=66,36,24,126,60,24,24,24
160 DEFGR$(2)=129,66,36,24,24,36,66,129
170 DEFGR$(3)=255,129,66,36,24,36,66,129
180 DEFGR$(4)=24,60,102,255,102,102,60,24
190 DEFGR$(5)=0,126,129,153,129,129,126,0
200 DEFGR$(6)=0,24,24,126,24,24,0,0
210 DEFGR$(7)=0,102,60,24,60,102,0,0
220 DEFGR$(8)=24,24,255,126,255,24,24,24
230 DEFGR$(9)=129,195,231,129,129,231,195,129

240 REM ============================================================
241 REM STREAM INITIALIZATION
242 REM ============================================================
243 REM Each stream starts with randomized properties so the screen
244 REM does not look like 40 identical columns falling together.
250 FOR STREAM=0 TO 39

260 REM COLNUM(STREAM) is fixed: stream 0 is column 1, stream 1 is column 2, etc.
261 REM LOCATE uses 1-based column coordinates in this program.
270 COLNUM(STREAM)=STREAM+1

280 REM FALLSPEED(STREAM) is either 1 or 2.  A value of 1 falls smoothly; a value
281 REM of 2 falls faster and skips every other row between frames.
290 FALLSPEED(STREAM)=1+INT(RND*2)

300 REM GLYPHBASE(STREAM) chooses which of the 10 custom glyphs starts
301 REM the stream. The draw routine adds PART to this value so each row
302 REM in the stream uses a different glyph.
310 GLYPHBASE(STREAM)=INT(RND*10)

320 REM TRAILSIZE(STREAM) is the visible length of the stream.  INT(RND*5) gives
321 REM values 0..4, so the final length is 4..8 glyphs.
330 TRAILSIZE(STREAM)=4+INT(RND*5)

340 REM Start some streams above the top of the screen.  Negative HEADROW
341 REM means the stream exists but is not fully visible yet; it will
342 REM enter the screen gradually over the next frames.
350 HEADROW(STREAM)=-INT(RND*TRAILSIZE(STREAM))

360 NEXT STREAM

370 REM ============================================================
371 REM RANDOM GENERATOR WARM-UP
372 REM ============================================================
373 REM This consumes some random values before the visible animation.
374 REM On small BASIC systems, early pseudo-random values can sometimes
375 REM look patterned, so this helps decorrelate the initial state.
380 FOR WARMUP=1 TO 60: RANDOMVALUE=RND:NEXT WARMUP

390 REM ============================================================
391 REM MAIN ANIMATION LOOP
392 REM ============================================================
393 REM One loop iteration is one animation frame:
394 REM   1. Draw all streams.
395 REM   2. Erase the old tail of each stream.
396 REM   3. Move each stream downward.
397 REM   4. Reset streams that have moved past the bottom.
398 REM   5. Delay briefly so the animation is visible.
400 GOSUB 900

410 REM Loop over every stream and update its position.
420 FOR STREAM=0 TO 39

430 REM The tail is the last visible row of the stream before movement.
431 REM If HEADROW is the head/top row, then HEADROW+TRAILSIZE-1 is the bottom/tail row.
440 TAILROW=HEADROW(STREAM)+TRAILSIZE(STREAM)-1

450 REM Only erase the tail if it is actually inside the visible screen.
451 REM Rows below 0 or above 23 are outside the 24-line display area.
460 IF TAILROW<0 OR TAILROW>23 THEN GOTO 480

470 REM Erase the old tail cell by printing a space over it.
471 REM This is what makes each stream appear to move instead of leaving
472 REM a permanent trail all the way down the screen.
475 LOCATE COLNUM(STREAM),TAILROW: PRINT " ";

480 REM Move the stream downward by its speed.
490 HEADROW(STREAM)=HEADROW(STREAM)+FALLSPEED(STREAM)

500 REM If the head/top has moved beyond row 23, the stream is finished.
501 REM Give it new random properties and restart it above the screen.
510 IF HEADROW(STREAM)>23 THEN TRAILSIZE(STREAM)=4+INT(RND*5): FALLSPEED(STREAM)=1+INT(RND*2): GLYPHBASE(STREAM)=INT(RND*10): HEADROW(STREAM)=-INT(RND*TRAILSIZE(STREAM))

520 NEXT STREAM

530 REM Simple busy-wait delay.  Larger values slow the animation down.
531 REM This is a classic BASIC timing technique on machines without a
532 REM convenient frame timer.
540 FOR DELAY=1 TO 8:NEXT DELAY

550 REM Repeat forever.
560 GOTO 400

900 REM ============================================================
910 REM DRAW MATRIX STREAMS SUBROUTINE
920 REM ============================================================
921 REM This routine draws every currently visible character in every
922 REM stream.  It does not move the streams; movement happens in the
923 REM main loop after drawing.
924 REM
925 REM The subroutine is called once per frame with GOSUB 900, and it
926 REM returns to the main loop at the RETURN statement near the end.
930 FOR STREAM=0 TO 39

940 REM Draw every glyph position PART in the current stream.
941 REM PART=0 is the stream head/top.  Larger PART values are farther down
942 REM the stream body.
950 FOR PART=0 TO TRAILSIZE(STREAM)-1

960 REM Convert stream-relative position PART into an absolute screen row.
970 DRAWROW=HEADROW(STREAM)+PART

980 REM Skip glyphs that are still above the top of the screen.
990 IF DRAWROW<0 THEN GOTO 1110

1000 REM Skip glyphs that have gone below the bottom of the screen.
1010 IF DRAWROW>23 THEN GOTO 1110

1020 REM Choose which custom glyph to draw.
1021 REM
1022 REM GLYPHBASE(STREAM)+PART makes each row of the stream use a neighboring glyph.
1023 REM The expression subtracts 10 times the integer quotient, which
1024 REM is a manual modulo operation:
1025 REM   SYMBOL = (GLYPHBASE(STREAM)+PART) MOD 10
1026 REM This keeps SYMBOL in the valid range 0..9.
1030 SYMBOL=(GLYPHBASE(STREAM)+PART)-10*INT((GLYPHBASE(STREAM)+PART)/10)

1040 REM Move the cursor to this stream's column and the current row.
1050 LOCATE COLNUM(STREAM),DRAWROW

1060 REM Choose color before printing.
1061 REM
1062 REM If PART=0, this is the stream head.  The head is usually color 3,
1063 REM but sometimes flashes color 7.
1064 REM
1065 REM If PART is not 0, this is the body/tail.  The body is usually
1066 REM color 2, but sometimes flashes color 7.
1067 REM
1068 REM The compact nested IF keeps the code short, but it reads as:
1069 REM   - head: 20 percent chance of bright color 7, else color 3
1070 REM   - body: 5 percent chance of bright color 7, else color 2
1080 IF PART=0 THEN IF RND<0.2 THEN COLOR 7,0 ELSE COLOR 3,0 ELSE IF RND<0.05 THEN COLOR 7,0 ELSE COLOR 2,0

1090 REM Print the selected custom graphic character.
1100 PRINT GR$(SYMBOL);

1110 NEXT PART

1120 REM Restore the default foreground color after finishing a stream.
1130 COLOR 2,0

1140 REM Advance the glyph base so the symbols mutate over time even
1141 REM when the stream remains in the same column.
1150 GLYPHBASE(STREAM)=GLYPHBASE(STREAM)+1

1160 REM Wrap GLYPHBASE(STREAM) back into the 0..9 custom-glyph range.
1170 IF GLYPHBASE(STREAM)>9 THEN GLYPHBASE(STREAM)=0

1180 NEXT STREAM

1190 REM Return to the main animation loop after all streams are drawn.
1200 RETURN
