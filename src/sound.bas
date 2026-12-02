'second param to SOUND indicates the note, derived from: 3579545 / 32 / <note frequency in Hz, e.g. 440 for A> 
'(note 3579545 is for NTSC; for PAL use 4000000)

'''first param to SOUND is one of these constants:
CONST SOUND_CHANNEL_A = 0
CONST SOUND_CHANNEL_B = 1
CONST SOUND_CHANNEL_C = 2
CONST SOUND_CHANNEL_ENVELOPE = 3
CONST SOUND_NOISE_AND_MIX_REGISTER = 4
CONST SOUND_ENVELOPE_ENABLE = 48

' can set 5-9 for first param, but only available with the secondary PSG in the ECS add-on module

' reference for notes and frequency: https://pages.mtu.edu/~suits/notefreqs.html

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

'end-of-turn chime: exact PSG register values that the original game's EXEC writes for its end-of-round tune
'(L_5FEF, X_PIANO_TUNE), captured with the jzintv debugger (w 1F0 1FD)
'3 notes ("bing" C5, "bong" C4, "bung" F4); each is the same note in 3 octaves on channels A, B, C, with a slow fade
CONST CHIME_BING_TONE_A = $0D6 'C5
CONST CHIME_BING_TONE_B = $06B 'C6
CONST CHIME_BING_TONE_C = $035 'C7
CONST CHIME_BONG_TONE_A = $1AC 'C4
CONST CHIME_BONG_TONE_B = $0D6 'C5
CONST CHIME_BONG_TONE_C = $06B 'C6
CONST CHIME_BUNG_TONE_A = $140 'F4
CONST CHIME_BUNG_TONE_B = $0A0 'F5
CONST CHIME_BUNG_TONE_C = $050 'F6
CONST CHIME_VOLUME = $3F '$1FB-$1FD: volume controlled by the envelope
CONST CHIME_ENVELOPE = $2000 '$1F3/$1F7
CONST CHIME_ENVELOPE_SHAPE = 0 '$1FA: fade out once, then stay silent

'how long each note plays, and the silence after it, in frames (PAL: same times at 50 frames/sec)
CONST CHIME_NTSC_NOTE_FRAMES = 60
CONST CHIME_NTSC_GAP_FRAMES = 56
CONST CHIME_NTSC_LAST_NOTE_FRAMES = 72
CONST CHIME_NTSC_LAST_GAP_FRAMES = 8
CONST CHIME_PAL_NOTE_FRAMES = 50
CONST CHIME_PAL_GAP_FRAMES = 47
CONST CHIME_PAL_LAST_NOTE_FRAMES = 60
CONST CHIME_PAL_LAST_GAP_FRAMES = 7

'PROCEDURE play_chime_note: plays one note of the end-of-turn chime, then the silence after it
'PRECONDITIONS:
'   the note's tones are already set on channels A, B, C (each note's procedure does this, so the tone periods don't
'   need 16-bit variables, which are scarce)
'PARAMETERS:
'   chime_note_frames: how long the note plays
'   chime_gap_frames: how long the silence after it lasts
play_chime_note:    PROCEDURE
    DIM chime_note_frames, chime_gap_frames

    SOUND SOUND_NOISE_AND_MIX_REGISTER, 0, SOUND_MIX_ALL_TONES
    SOUND SOUND_CHANNEL_ENVELOPE, CHIME_ENVELOPE, CHIME_ENVELOPE_SHAPE
    FOR i = 1 TO chime_note_frames
        WAIT
    NEXT i

    SOUND SOUND_CHANNEL_A,,0
    SOUND SOUND_CHANNEL_B,,0
    SOUND SOUND_CHANNEL_C,,0
    FOR i = 1 TO chime_gap_frames
        WAIT
    NEXT i
END

'play first note of end-of-turn chime ("bing!")
'the original's tune stops whatever sound effect was playing, so this does too
play_sound_bing:   PROCEDURE
    GOSUB stop_sfx

    SOUND SOUND_CHANNEL_A, CHIME_BING_TONE_A, CHIME_VOLUME
    SOUND SOUND_CHANNEL_B, CHIME_BING_TONE_B, CHIME_VOLUME
    SOUND SOUND_CHANNEL_C, CHIME_BING_TONE_C, CHIME_VOLUME
    IF NTSC THEN
        chime_note_frames = CHIME_NTSC_NOTE_FRAMES
        chime_gap_frames = CHIME_NTSC_GAP_FRAMES
    ELSE
        chime_note_frames = CHIME_PAL_NOTE_FRAMES
        chime_gap_frames = CHIME_PAL_GAP_FRAMES
    END IF
    GOSUB play_chime_note
END

'play second note of end-of-turn chime ("bong!")
play_sound_bong:    PROCEDURE
    SOUND SOUND_CHANNEL_A, CHIME_BONG_TONE_A, CHIME_VOLUME
    SOUND SOUND_CHANNEL_B, CHIME_BONG_TONE_B, CHIME_VOLUME
    SOUND SOUND_CHANNEL_C, CHIME_BONG_TONE_C, CHIME_VOLUME
    IF NTSC THEN
        chime_note_frames = CHIME_NTSC_NOTE_FRAMES
        chime_gap_frames = CHIME_NTSC_GAP_FRAMES
    ELSE
        chime_note_frames = CHIME_PAL_NOTE_FRAMES
        chime_gap_frames = CHIME_PAL_GAP_FRAMES
    END IF
    GOSUB play_chime_note
END

'play third note of end-of-turn chime ("bung!")
play_sound_bung:    PROCEDURE
    SOUND SOUND_CHANNEL_A, CHIME_BUNG_TONE_A, CHIME_VOLUME
    SOUND SOUND_CHANNEL_B, CHIME_BUNG_TONE_B, CHIME_VOLUME
    SOUND SOUND_CHANNEL_C, CHIME_BUNG_TONE_C, CHIME_VOLUME
    IF NTSC THEN
        chime_note_frames = CHIME_NTSC_LAST_NOTE_FRAMES
        chime_gap_frames = CHIME_NTSC_LAST_GAP_FRAMES
    ELSE
        chime_note_frames = CHIME_PAL_LAST_NOTE_FRAMES
        chime_gap_frames = CHIME_PAL_LAST_GAP_FRAMES
    END IF
    GOSUB play_chime_note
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

'PROCEDURE play_sound_click_over_music: the same click (same tone and envelope), but on channel C, for while the title
'   music plays (see options.bas). PLAY SIMPLE only writes channels A and B, and leaves the mixer at $38 (all tones on,
'   noise off) since the title music has no drums; so this doesn't touch the mixer, and the music keeps going
'PRECONDITIONS:
'   none
'RETURNS:
'   nothing
play_sound_click_over_music:    PROCEDURE
    SOUND SOUND_CHANNEL_C, SOUND_CLICK_TONE_A, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_ENVELOPE, SOUND_CLICK_ENVELOPE, SOUND_CLICK_ENVELOPE_SHAPE

    FOR i = 1 TO SOUND_CLICK_FRAMES
        WAIT
    NEXT i

    SOUND SOUND_CHANNEL_C,,0
END



'''

'non-blocking sound effects: the original game plays these through the EXEC while the game keeps running,
'so instead of WAIT loops they are started by play_sfx_* and then played one frame at a time by update_sfx
'register values are the exact ones the original writes, frame by frame, captured with the jzintv debugger (w 1F0 1FD)
'all three last 254 frames in the original, then the EXEC silences the PSG
CONST SFX_NONE      = 0
CONST SFX_SMITE     = 1 'a building, crop or rebel is destroyed (original L_5FB6)
CONST SFX_SINK      = 2 'a boat sinks (original L_5FA8)
CONST SFX_CROP_RAIN = 3 'rain on crops earned a gold bar (original L_5F97)
CONST SFX_RAZZ      = 4 'invalid input (original X_PLAY_RAZZ2 in the EXEC); played by play_sound_bzzt

CONST SFX_FRAMES = 254
CONST SFX_ENVELOPE = $38F6 '$1F3/$1F7: same for all three
CONST SFX_MIX_ALL_ON = $00 '$1F8: tones and noise on for all channels, same for all three

'priorities from the original's sound data; a new effect only starts if nothing is playing or it has a higher priority
'(e.g. a second crop rain gold bar while the first one's sound is playing does not restart it, as in the original)
CONST SFX_SMITE_PRIORITY     = $82
CONST SFX_SINK_PRIORITY      = $82
CONST SFX_CROP_RAIN_PRIORITY = $81
CONST SFX_RAZZ_PRIORITY      = 5 'the original's X_PLAY_RAZZ2 passes 5 to the EXEC's sound player, so it doesn't cut off the sounds above

CONST SFX_SMITE_TONE_A = $26C
CONST SFX_SMITE_TONE_B = $169
CONST SFX_SMITE_TONE_C = $136
CONST SFX_SINK_TONE_A = $06C
CONST SFX_SINK_TONE_B = $069
CONST SFX_SINK_TONE_C = $036
CONST SFX_SMITE_SINK_NOISE_START = $09 'first frame only
CONST SFX_SMITE_SINK_NOISE = $18 'every frame after the first
CONST SFX_SMITE_SINK_ENVELOPE_SHAPE = 0 'fade out once, then stay silent

CONST SFX_CROP_RAIN_TONE_A = $FC 'each frame these go down by the amounts below (low byte only, wrapping around past 0, as in the original)
CONST SFX_CROP_RAIN_TONE_B = $0D
CONST SFX_CROP_RAIN_TONE_C = $F8
CONST SFX_CROP_RAIN_TONE_A_STEP = 10
CONST SFX_CROP_RAIN_TONE_B_STEP = 7
CONST SFX_CROP_RAIN_TONE_C_STEP = 15
CONST SFX_CROP_RAIN_NOISE_START = $18 'first frame only
CONST SFX_CROP_RAIN_NOISE = $17 'every frame after the first
CONST SFX_CROP_RAIN_ENVELOPE_SHAPE = 14 'up, down, up, down... (continue + attack + alternate)

'PROCEDURE init_sfx: no sound effect playing at start
init_sfx:   PROCEDURE
    DIM sfx_current, sfx_priority, sfx_frame
    DIM sfx_end_frame 'the effect stops on this frame
    DIM sfx_tone_a, sfx_tone_b, sfx_tone_c 'for the crop rain sound, which changes its tones every frame

    sfx_current = SFX_NONE
    sfx_priority = 0
    sfx_frame = 0
END

'PROCEDURE stop_sfx: stops the current sound effect without touching the PSG (for a sound that takes over the PSG, such as the end-of-turn chime)
stop_sfx:   PROCEDURE
    sfx_current = SFX_NONE
    sfx_priority = 0
END

'PROCEDURE play_sfx_smite: starts the "you've been smited" sound (building, crop or rebel destroyed)
play_sfx_smite: PROCEDURE
    IF sfx_current <> SFX_NONE THEN
        IF SFX_SMITE_PRIORITY <= sfx_priority THEN
            RETURN
        END IF
    END IF

    sfx_current = SFX_SMITE
    sfx_priority = SFX_SMITE_PRIORITY
    sfx_frame = 0
    sfx_end_frame = SFX_FRAMES
    SOUND SOUND_CHANNEL_A, SFX_SMITE_TONE_A, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_B, SFX_SMITE_TONE_B, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_C, SFX_SMITE_TONE_C, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_NOISE_AND_MIX_REGISTER, SFX_SMITE_SINK_NOISE_START, SFX_MIX_ALL_ON
    SOUND SOUND_CHANNEL_ENVELOPE, SFX_ENVELOPE, SFX_SMITE_SINK_ENVELOPE_SHAPE
END

'PROCEDURE play_sfx_sink: starts the boat sinking sound
play_sfx_sink:  PROCEDURE
    IF sfx_current <> SFX_NONE THEN
        IF SFX_SINK_PRIORITY <= sfx_priority THEN
            RETURN
        END IF
    END IF

    sfx_current = SFX_SINK
    sfx_priority = SFX_SINK_PRIORITY
    sfx_frame = 0
    sfx_end_frame = SFX_FRAMES
    SOUND SOUND_CHANNEL_A, SFX_SINK_TONE_A, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_B, SFX_SINK_TONE_B, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_C, SFX_SINK_TONE_C, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_NOISE_AND_MIX_REGISTER, SFX_SMITE_SINK_NOISE_START, SFX_MIX_ALL_ON
    SOUND SOUND_CHANNEL_ENVELOPE, SFX_ENVELOPE, SFX_SMITE_SINK_ENVELOPE_SHAPE
END

'PROCEDURE play_sfx_crop_rain: starts the sound for rain on crops earning a gold bar
play_sfx_crop_rain: PROCEDURE
    IF sfx_current <> SFX_NONE THEN
        IF SFX_CROP_RAIN_PRIORITY <= sfx_priority THEN
            RETURN
        END IF
    END IF

    sfx_current = SFX_CROP_RAIN
    sfx_priority = SFX_CROP_RAIN_PRIORITY
    sfx_frame = 0
    sfx_end_frame = SFX_FRAMES
    sfx_tone_a = SFX_CROP_RAIN_TONE_A
    sfx_tone_b = SFX_CROP_RAIN_TONE_B
    sfx_tone_c = SFX_CROP_RAIN_TONE_C
    SOUND SOUND_CHANNEL_A, sfx_tone_a, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_B, sfx_tone_b, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_C, sfx_tone_c, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_NOISE_AND_MIX_REGISTER, SFX_CROP_RAIN_NOISE_START, SFX_MIX_ALL_ON
    SOUND SOUND_CHANNEL_ENVELOPE, SFX_ENVELOPE, SFX_CROP_RAIN_ENVELOPE_SHAPE
END

'PROCEDURE play_sound_bzzt: starts the bzzt sound to indicate something negative, such as invalid input
'   same as the original game's "razz" sound (X_PLAY_RAZZ2 in the EXEC); plays in the background like the other effects, so the game doesn't pause
play_sound_bzzt:    PROCEDURE
    IF sfx_current <> SFX_NONE THEN
        IF SFX_RAZZ_PRIORITY <= sfx_priority THEN
            RETURN
        END IF
    END IF

    sfx_current = SFX_RAZZ
    sfx_priority = SFX_RAZZ_PRIORITY
    sfx_frame = 0
    IF NTSC THEN
        sfx_end_frame = SOUND_RAZZ_NTSC_FRAMES
    ELSE
        sfx_end_frame = SOUND_RAZZ_PAL_FRAMES
    END IF
    SOUND SOUND_NOISE_AND_MIX_REGISTER, SOUND_EXEC_NOISE, SOUND_MIX_ALL_TONES
    SOUND SOUND_CHANNEL_A, SOUND_RAZZ_TONE_A, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_B, SOUND_RAZZ_TONE_B, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_C, SOUND_RAZZ_TONE_C, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_ENVELOPE, SOUND_RAZZ_ENVELOPE, SOUND_RAZZ_ENVELOPE_SHAPE
END

'PROCEDURE update_sfx: plays the current sound effect's next frame; call once per frame, before anything that may start a new effect that frame
update_sfx: PROCEDURE
    IF sfx_current = SFX_NONE THEN
        RETURN
    END IF

    sfx_frame = sfx_frame + 1

    IF sfx_frame = sfx_end_frame THEN 'done: silence, like the EXEC does
        SOUND SOUND_CHANNEL_A,,0
        SOUND SOUND_CHANNEL_B,,0
        SOUND SOUND_CHANNEL_C,,0
        SOUND SOUND_NOISE_AND_MIX_REGISTER, 0, SOUND_MIX_ALL_TONES
        sfx_current = SFX_NONE
        sfx_priority = 0
        RETURN
    END IF

    IF sfx_current = SFX_CROP_RAIN THEN
        sfx_tone_a = sfx_tone_a - SFX_CROP_RAIN_TONE_A_STEP 'wraps around past 0, as in the original
        sfx_tone_b = sfx_tone_b - SFX_CROP_RAIN_TONE_B_STEP
        sfx_tone_c = sfx_tone_c - SFX_CROP_RAIN_TONE_C_STEP
        SOUND SOUND_CHANNEL_A, sfx_tone_a, SOUND_ENVELOPE_ENABLE
        SOUND SOUND_CHANNEL_B, sfx_tone_b, SOUND_ENVELOPE_ENABLE
        SOUND SOUND_CHANNEL_C, sfx_tone_c, SOUND_ENVELOPE_ENABLE
        SOUND SOUND_NOISE_AND_MIX_REGISTER, SFX_CROP_RAIN_NOISE, SFX_MIX_ALL_ON
    ELSEIF sfx_current = SFX_SMITE OR sfx_current = SFX_SINK THEN
        IF sfx_frame = 1 THEN 'smite and sink: only the noise changes, once, after the first frame
            SOUND SOUND_NOISE_AND_MIX_REGISTER, SFX_SMITE_SINK_NOISE, SFX_MIX_ALL_ON
        END IF
    END IF
    'razz: nothing changes until it stops
END
