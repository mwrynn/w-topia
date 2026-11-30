'play first tone in end-of-turn chime ("bing")

'second param to SOUND indicates the note, derived from: 3579545 / 32 / <note frequency in Hz, e.g. 440 for A> 
'(note 3579545 is for NTSC; for PAL use 4000000)

CONST SOUND_NTSC_DURATION_1_10TH_SEC = 6
CONST SOUND_PAL_DURATION_1_10TH_SEC = 5

'''first param to SOUND is one of these constants:
CONST SOUND_CHANNEL_A = 0
CONST SOUND_CHANNEL_B = 1
CONST SOUND_CHANNEL_C = 2
CONST SOUND_CHANNEL_ENVELOPE = 3
CONST SOUND_NOISE_AND_MIX_REGISTER = 4
CONST SOUND_ENVELOPE_ENABLE = 48

' can set 5-9 for first param, but only available with the secondary PSG in the ECS add-on module

' reference for notes and frequency: https://pages.mtu.edu/~suits/notefreqs.html

'harcoding instead of calculating these, mostly because of 16-bit overflow
'tones actually sounded right when testing it calculated,
'but received "number exceeds 16 bits" warnings
'will need separate consts and perhaps set of functions entirely if we choose to support PAL
CONST NTSC_SOUND_TONE_C5 = 214 '3579545 / 32 / 523 (523 is Hz for C5)
CONST NTSC_SOUND_TONE_C4 = 427 '3579545 / 32 / 262 (262 is Hz for C4)
CONST NTSC_SOUND_TONE_F4 = 321 '3579545 / 32 / 349 (349 is Hz for F4)
CONST NTSC_SOUND_TONE_F1 = 2542 '3579545 / 32 / 44 (44 is Hz for F1)

CONST PAL_SOUND_TONE_C5 = 239 '4000000 / 32 / 523 (523 is Hz for C5)
CONST PAL_SOUND_TONE_C4 = 477 '4000000 / 32 / 262 (262 is Hz for C4)
CONST PAL_SOUND_TONE_F4 = 358 '4000000 / 32 / 349 (349 is Hz for F4)
CONST PAL_SOUND_TONE_F1 = 2841 '4000000 / 32 / 44 (44 is Hz for F1)

'razz (bzzt) and click: exact PSG register values that the original game's EXEC writes for these sounds,
'captured with the jzintv debugger (w 1F0 1FD) while running the original
'these are raw register values, so they are the same for NTSC and PAL (as they are in the EXEC)
CONST SOUND_RAZZ_TONE_A = 24 '$1F0/$1F4
CONST SOUND_RAZZ_TONE_B = 48 '$1F1/$1F5
CONST SOUND_RAZZ_TONE_C = 96 '$1F2/$1F6
CONST SOUND_RAZZ_ENVELOPE = 51 '$1F3/$1F7
CONST SOUND_RAZZ_ENVELOPE_SHAPE = 8 '$1FA: repeating sawtooth down
CONST SOUND_RAZZ_NTSC_FRAMES = 30 'EXEC plays it for 445444 cpu cycles = 30 frames (0.5 sec)
CONST SOUND_RAZZ_PAL_FRAMES = 25 'same 0.5 sec at 50 frames/sec

CONST SOUND_CLICK_TONE_A = 24 '$1F0/$1F4
CONST SOUND_CLICK_ENVELOPE = 128 '$1F3/$1F7
CONST SOUND_CLICK_ENVELOPE_SHAPE = 0 '$1FA: fade out once, then stay silent
CONST SOUND_CLICK_FRAMES = 2 'fade is done by then

CONST SOUND_EXEC_NOISE = 1 '$1F9: the EXEC always writes 1 here; noise isn't mixed in for either sound
CONST SOUND_MIX_ALL_TONES = $38 '$1F8: tones A, B, C on; noise off (IntyBASIC's default too)
CONST SOUND_MIX_TONE_A_ONLY = $3E '$1F8: tone A on; tones B, C off; noise off

'play first tone in end-of-turn chime ("bing!")
play_sound_bing:   PROCEDURE
    IF NTSC THEN
        GOSUB play_sound_bing_ntsc
    ELSE
        GOSUB play_sound_bing_pal
    END IF
END

play_sound_bing_ntsc:   PROCEDURE
    SOUND SOUND_CHANNEL_A, NTSC_SOUND_TONE_C5, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_ENVELOPE, 6000, 8
    FOR i = 0 TO SOUND_NTSC_DURATION_1_10TH_SEC * 10
        WAIT
    NEXT i
    FOR i = 0 TO 60
        SOUND SOUND_CHANNEL_A,,0
    NEXT i
    WAIT
END

play_sound_bing_pal:    PROCEDURE
    SOUND SOUND_CHANNEL_A, PAL_SOUND_TONE_C5, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_ENVELOPE, 6000, 8
    FOR i = 0 TO SOUND_PAL_DURATION_1_10TH_SEC * 10
        WAIT
    NEXT i
    FOR i = 0 TO 50
        SOUND SOUND_CHANNEL_A,,0
    NEXT i
    WAIT
END

play_sound_bong:    PROCEDURE
    IF NTSC THEN
        GOSUB play_sound_bong_ntsc
    ELSE
        GOSUB play_sound_bong_pal
    END IF
END

'play second tone in end-of-turn chime ("bong!")
play_sound_bong_ntsc:    PROCEDURE
    FOR i = 0 TO SOUND_NTSC_DURATION_1_10TH_SEC * 10
        SOUND SOUND_CHANNEL_A, NTSC_SOUND_TONE_C4, 10
        WAIT
    NEXT i

    FOR i = 0 TO 60
        SOUND SOUND_CHANNEL_A,,0
        WAIT 
    NEXT i
END

play_sound_bong_pal:    PROCEDURE
    FOR i = 0 TO SOUND_PAL_DURATION_1_10TH_SEC * 10
        SOUND SOUND_CHANNEL_A, PAL_SOUND_TONE_C4, 10
        WAIT
    NEXT i

    FOR i = 0 TO 50
        SOUND SOUND_CHANNEL_A,,0
        WAIT
    NEXT i
END

play_sound_bung:    PROCEDURE
    IF NTSC THEN
        GOSUB play_sound_bung_ntsc
    ELSE
        GOSUB play_sound_bung_pal
    END IF
END

'play third tone in end-of-turn chime ("bung!")
play_sound_bung_ntsc:    PROCEDURE
    FOR i = 0 TO SOUND_NTSC_DURATION_1_10TH_SEC * 10
        SOUND SOUND_CHANNEL_A, NTSC_SOUND_TONE_F4, 10
        WAIT
    NEXT i

    SOUND SOUND_CHANNEL_A,,0
END

play_sound_bung_pal:    PROCEDURE
    FOR i = 0 TO SOUND_PAL_DURATION_1_10TH_SEC * 10
        SOUND SOUND_CHANNEL_A, PAL_SOUND_TONE_F4, 10
        WAIT
    NEXT i

    SOUND SOUND_CHANNEL_A,,0
END

'play bzzt sound to indicate something negative; such as when there is invalid input
'same as the original game's "razz" sound (X_PLAY_RAZZ2 in the EXEC)
play_sound_bzzt:    PROCEDURE
    SOUND SOUND_NOISE_AND_MIX_REGISTER, SOUND_EXEC_NOISE, SOUND_MIX_ALL_TONES
    SOUND SOUND_CHANNEL_A, SOUND_RAZZ_TONE_A, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_B, SOUND_RAZZ_TONE_B, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_C, SOUND_RAZZ_TONE_C, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_ENVELOPE, SOUND_RAZZ_ENVELOPE, SOUND_RAZZ_ENVELOPE_SHAPE

    IF NTSC THEN
        FOR i = 1 TO SOUND_RAZZ_NTSC_FRAMES
            WAIT
        NEXT i
    ELSE
        FOR i = 1 TO SOUND_RAZZ_PAL_FRAMES
            WAIT
        NEXT i
    END IF

    SOUND SOUND_CHANNEL_A,,0
    SOUND SOUND_CHANNEL_B,,0
    SOUND SOUND_CHANNEL_C,,0
END

'play gentle "click" sound to indicate input received successfully
'same as the original game's key click (from the EXEC)
play_sound_click:   PROCEDURE
    SOUND SOUND_NOISE_AND_MIX_REGISTER, SOUND_EXEC_NOISE, SOUND_MIX_TONE_A_ONLY
    SOUND SOUND_CHANNEL_A, SOUND_CLICK_TONE_A, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_ENVELOPE, SOUND_CLICK_ENVELOPE, SOUND_CLICK_ENVELOPE_SHAPE

    FOR i = 1 TO SOUND_CLICK_FRAMES
        WAIT
    NEXT i

    SOUND SOUND_CHANNEL_A,,0
    SOUND SOUND_NOISE_AND_MIX_REGISTER, SOUND_EXEC_NOISE, SOUND_MIX_ALL_TONES
END

play_sound_destroy:   PROCEDURE
    FOR i = 0 TO SOUND_NTSC_DURATION_1_10TH_SEC * 5
        SOUND SOUND_CHANNEL_A, NTSC_SOUND_TONE_F4, 10
        WAIT
    NEXT i

    SOUND SOUND_CHANNEL_A,,0
END
