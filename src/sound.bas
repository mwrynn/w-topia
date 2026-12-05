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

    'the game stands still during the chime (see end_turn), but a building crumbling under a rebel from the end of the
    'turn, the rebel materializing, and lost crops crumbling, play on (in the original, they're already done when the
    'scores show)
    SOUND SOUND_NOISE_AND_MIX_REGISTER, 0, SOUND_MIX_ALL_TONES
    SOUND SOUND_CHANNEL_ENVELOPE, CHIME_ENVELOPE, CHIME_ENVELOPE_SHAPE
    FOR i = 1 TO chime_note_frames
        GOSUB update_destroy_building_anims
        GOSUB update_lost_crops
        WAIT
    NEXT i

    SOUND SOUND_CHANNEL_A,,0
    SOUND SOUND_CHANNEL_B,,0
    SOUND SOUND_CHANNEL_C,,0
    FOR i = 1 TO chime_gap_frames
        GOSUB update_destroy_building_anims
        GOSUB update_lost_crops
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
CONST SFX_FISH      = 5 'fishing earned a gold bar (original FISH_PLING), its tones rising every frame
CONST SFX_WOMPUS_CLICK  = 9 'the Wompus appeared somewhere: its little song, higher the higher up it is (see play_sfx_wompus_click)
CONST SFX_WOMPUS_CAUGHT = 10 'the Wompus was caught: a very short celebration tune (see play_sfx_wompus_caught)
CONST SFX_UPGRADE   = 8 'a building was upgraded: a short rising fanfare (see play_sfx_upgrade)
CONST SFX_CLICK     = 7 'a keypad key was pressed in the game (the EXEC's key click; see play_sfx_click)
CONST SFX_FISH_HELD = 6 'the same, with its tones held after the first frame (see SFX_FISH_FRAMES)

CONST SFX_FRAMES = 254
CONST SFX_ENVELOPE = $38F6 '$1F3/$1F7: same for all three
CONST SFX_MIX_ALL_ON = $00 '$1F8: tones and noise on for all channels, same for all three

'priorities from the original's sound data; a new effect only starts if nothing is playing or it has a higher priority
'(e.g. a second crop rain gold bar while the first one's sound is playing does not restart it, as in the original)
CONST SFX_SMITE_PRIORITY     = $82
CONST SFX_SINK_PRIORITY      = $82
CONST SFX_CROP_RAIN_PRIORITY = $81
CONST SFX_FISH_PRIORITY      = $7F 'from the original's sound data
CONST SFX_WOMPUS_CAUGHT_PRIORITY = $80 'like the other sounds for something the player did
CONST SFX_WOMPUS_CLICK_PRIORITY = 2 'just above a key click: it doesn't cut off anything else
CONST SFX_UPGRADE_PRIORITY   = $80 'like the other sounds for something the player did
CONST SFX_CLICK_PRIORITY     = 1 'the lowest: it doesn't cut off anything, and a razz for the same key press replaces it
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

'the fishing "pling" (original FISH_PLING), captured with the jzintv debugger (w 1F0 1FD), four times:
'- three tones, $0DD, $0CC and $00B, all scaled by the same random amount each time (seen: 0.78, 0.94, 1.38 and 1.25
'  times), in envelope mode, fading out once ($164F, shape 0); noise period $1F, but noise isn't mixed in
'- then the tones rise the same way as the crop rain sound's (the original's UC_5F74): each frame, the low byte of each
'  period goes down by 10, 7 and 15, wrapping around within the low byte (only those registers are written). it starts
'  in the first frame
'- in two of the four, the tones only did that twice, both in the first frame, and then held. that comes from the
'  original's routine also stepping the noise period, which the EXEC sets back each frame: when the routine ran twice
'  before the EXEC did, the noise wrapped around and the routine switched to stepping the noise down (which isn't
'  heard) and left the tones alone. which one happens depends on timing, so here it's picked at random, half and half
'- it lasts 46 frames (45.1 to 46.2 measured), then the EXEC silences the PSG
CONST SFX_FISH_TONE_A = $0DD
CONST SFX_FISH_TONE_B = $0CC
CONST SFX_FISH_TONE_C = $00B
CONST SFX_FISH_SCALE_MIN = 48 'the random scale, in 64ths: 48 to 88 (0.75 to 1.375 times), covering what was seen
CONST SFX_FISH_SCALE_RANGE = 41
CONST SFX_FISH_NTSC_FRAMES = 46
CONST SFX_FISH_PAL_FRAMES = 38 'the same time at 50 frames/sec
CONST SFX_FISH_NOISE = $1F
CONST SFX_FISH_ENVELOPE = $164F
CONST SFX_FISH_ENVELOPE_SHAPE = 0 'fade out once, then stay silent

'the PSG's low tone period registers, for sounds that change only those, as the original does (see SFX_FISH)
CONST PSG_CHANNEL_A_LOW = $1F0
CONST PSG_CHANNEL_B_LOW = $1F1
CONST PSG_CHANNEL_C_LOW = $1F2

'PROCEDURE init_sfx: no sound effect playing at start
init_sfx:   PROCEDURE
    DIM sfx_current, sfx_priority, sfx_frame
    DIM sfx_end_frame 'the effect stops on this frame
    DIM sfx_tone_a, sfx_tone_b, sfx_tone_c 'for the crop rain and fishing sounds, which change their tones every frame (for fishing, the low bytes)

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

'PROCEDURE play_sfx_fish: starts the sound for fishing earning a gold bar (see add_fish_catch)
play_sfx_fish:  PROCEDURE
    IF sfx_current <> SFX_NONE THEN
        IF SFX_FISH_PRIORITY <= sfx_priority THEN
            RETURN
        END IF
    END IF

    sfx_priority = SFX_FISH_PRIORITY
    sfx_frame = 0
    IF NTSC THEN
        sfx_end_frame = SFX_FISH_NTSC_FRAMES
    ELSE
        sfx_end_frame = SFX_FISH_PAL_FRAMES
    END IF

    'the tones, all scaled by the same random amount (tmp1, in 64ths; see SFX_FISH_SCALE_MIN). the low bytes are kept
    '(an 8-bit variable keeps just the low byte), since only they change from here on. each is worked out twice, rather
    'than keeping it in a 16-bit variable, as those are scarce and this only happens on a gold bar
    tmp1 = SFX_FISH_SCALE_MIN + RANDOM(SFX_FISH_SCALE_RANGE)
    sfx_tone_a = (SFX_FISH_TONE_A * tmp1) / 64
    sfx_tone_b = (SFX_FISH_TONE_B * tmp1) / 64
    sfx_tone_c = (SFX_FISH_TONE_C * tmp1) / 64
    SOUND SOUND_CHANNEL_A, (SFX_FISH_TONE_A * tmp1) / 64, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_B, (SFX_FISH_TONE_B * tmp1) / 64, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_C, (SFX_FISH_TONE_C * tmp1) / 64, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_NOISE_AND_MIX_REGISTER, SFX_FISH_NOISE, SOUND_MIX_ALL_TONES
    SOUND SOUND_CHANNEL_ENVELOPE, SFX_FISH_ENVELOPE, SFX_FISH_ENVELOPE_SHAPE

    'the first frame's rise: once, to keep rising every frame; or twice, to hold after this (see SFX_FISH)
    GOSUB fish_sfx_step
    IF RANDOM(2) THEN
        sfx_current = SFX_FISH
    ELSE
        sfx_current = SFX_FISH_HELD
        GOSUB fish_sfx_step
    END IF
END

'PROCEDURE fish_sfx_step: the fishing sound's tones rise a step: the low byte of each period goes down, wrapping around
'   within the low byte, and only the low registers are written (see SFX_FISH)
fish_sfx_step:  PROCEDURE
    sfx_tone_a = sfx_tone_a - SFX_CROP_RAIN_TONE_A_STEP 'the same steps as crop rain's (the same routine in the original)
    sfx_tone_b = sfx_tone_b - SFX_CROP_RAIN_TONE_B_STEP
    sfx_tone_c = sfx_tone_c - SFX_CROP_RAIN_TONE_C_STEP
    POKE PSG_CHANNEL_A_LOW, sfx_tone_a
    POKE PSG_CHANNEL_B_LOW, sfx_tone_b
    POKE PSG_CHANNEL_C_LOW, sfx_tone_c
END

'the upgrade fanfare (not in the original): a quick rising arpeggio, C, E, G, then high C held and fading, like a little
'"ta-da". channel A plays the notes and channel B the same an octave lower, for a fuller sound. tone periods are for NTSC
'(3579545 / 32 / the note's frequency), like the chime's
CONST SFX_UPGRADE_NOTE_FRAMES = 4 'each of the first 3 notes
CONST SFX_UPGRADE_LAST_NOTE = 3 'the high C, which is held
CONST SFX_UPGRADE_FRAMES = 26 'the 3 quick notes (12 frames), then the last one fading out over the rest
CONST SFX_UPGRADE_VOLUME = 13
upgrade_tones_a: 'C5, E5, G5, C6
    DATA $0D6, $0AA, $08F, $06B
upgrade_tones_b: 'an octave lower: C4, E4, G4, C5
    DATA $1AC, $153, $11D, $0D6

'PROCEDURE play_sfx_upgrade: starts the upgrade fanfare (see upgrade_at_cursor)
play_sfx_upgrade:   PROCEDURE
    IF sfx_current <> SFX_NONE THEN
        IF SFX_UPGRADE_PRIORITY <= sfx_priority THEN
            RETURN
        END IF
    END IF

    sfx_current = SFX_UPGRADE
    sfx_priority = SFX_UPGRADE_PRIORITY
    sfx_frame = 0
    sfx_end_frame = SFX_UPGRADE_FRAMES
    SOUND SOUND_NOISE_AND_MIX_REGISTER, SOUND_EXEC_NOISE, SOUND_MIX_ALL_TONES
    SOUND SOUND_CHANNEL_A, upgrade_tones_a(0), SFX_UPGRADE_VOLUME
    SOUND SOUND_CHANNEL_B, upgrade_tones_b(0), SFX_UPGRADE_VOLUME
    SOUND SOUND_CHANNEL_C,,0
END

'PROCEDURE upgrade_sfx_step: the upgrade fanfare's next frame (see update_sfx): the next note every
'   SFX_UPGRADE_NOTE_FRAMES frames, then the last one held, getting quieter each frame
upgrade_sfx_step:   PROCEDURE
    IF sfx_frame < SFX_UPGRADE_LAST_NOTE * SFX_UPGRADE_NOTE_FRAMES THEN
        IF sfx_frame % SFX_UPGRADE_NOTE_FRAMES = 0 THEN 'the next note
            tmp1 = sfx_frame / SFX_UPGRADE_NOTE_FRAMES
            SOUND SOUND_CHANNEL_A, upgrade_tones_a(tmp1), SFX_UPGRADE_VOLUME
            SOUND SOUND_CHANNEL_B, upgrade_tones_b(tmp1), SFX_UPGRADE_VOLUME
        END IF
    ELSE 'the high C: tmp1 is its volume, fading by 1 a frame
        tmp1 = SFX_UPGRADE_VOLUME - (sfx_frame - SFX_UPGRADE_LAST_NOTE * SFX_UPGRADE_NOTE_FRAMES)
        SOUND SOUND_CHANNEL_A, upgrade_tones_a(SFX_UPGRADE_LAST_NOTE), tmp1
        SOUND SOUND_CHANNEL_B, upgrade_tones_b(SFX_UPGRADE_LAST_NOTE), tmp1
    END IF
END

'the Wompus's sounds (FEATURE_WOMPUS; see wompus.bas), not in the original
'its song: a little 3-note tune, one of two at random, as if it's singing, each time it pops up. the pitch goes by the
'row it's on (sfx_tone_a: the base tone period; see wompus_show); each note's period is the base times its number in
'16ths (smaller is higher): "hoo-hee-hoo" (root, a fourth up, root) or "hoo-hee-hii" (root, a third up, a fifth up)
CONST WOMPUS_SONG_NOTES = 3
CONST WOMPUS_SONG_NOTE_FRAMES = 5
CONST WOMPUS_SONG_VOLUME = 11 'of 15
wompus_song_notes: '2 tunes of WOMPUS_SONG_NOTES notes each
    DATA 16, 12, 16
    DATA 16, 13, 11
'its catch tune: a very short celebration, "da-da-da-da-da-DAA": quick notes up and down a high C chord, then the C
'above, held and fading. channel A plays the tune and channel B the same an octave lower. tone periods are for NTSC
'(3579545 / 32 / the note's frequency), like the chime's
CONST WOMPUS_TUNE_NOTES = 6
CONST WOMPUS_TUNE_NOTE_FRAMES = 3 'each note but the last
CONST WOMPUS_TUNE_FRAMES = 28 'the first 5 notes (15 frames), then the last one fading out over the rest
CONST WOMPUS_TUNE_VOLUME = 13
wompus_tune_a: 'C6, E6, G6, E6, G6, C7
    DATA $06B, $055, $047, $055, $047, $035
wompus_tune_b: 'an octave lower
    DATA $0D6, $0AA, $08F, $0AA, $08F, $06B

'PROCEDURE play_sfx_wompus_click: starts the Wompus's song (see above); sfx_tone_b keeps which tune it is (0 or 1)
'PARAMETERS:
'   sfx_tone_a: the base tone period (see wompus_show)
play_sfx_wompus_click:  PROCEDURE
    IF sfx_current <> SFX_NONE THEN
        IF SFX_WOMPUS_CLICK_PRIORITY <= sfx_priority THEN
            RETURN
        END IF
    END IF

    sfx_current = SFX_WOMPUS_CLICK
    sfx_priority = SFX_WOMPUS_CLICK_PRIORITY
    sfx_frame = 0
    sfx_end_frame = WOMPUS_SONG_NOTES * WOMPUS_SONG_NOTE_FRAMES
    sfx_tone_b = RANDOM(2)
    SOUND SOUND_NOISE_AND_MIX_REGISTER, SOUND_EXEC_NOISE, SOUND_MIX_TONE_A_ONLY
    GOSUB wompus_song_note
END

'PROCEDURE wompus_song_note: plays the song's note for sfx_frame (0, 5 or 10)
wompus_song_note:   PROCEDURE
    SOUND SOUND_CHANNEL_A, sfx_tone_a * wompus_song_notes(sfx_tone_b * WOMPUS_SONG_NOTES + sfx_frame / WOMPUS_SONG_NOTE_FRAMES) / 16, WOMPUS_SONG_VOLUME
END

'PROCEDURE play_sfx_wompus_caught: starts the Wompus's catch tune (see above)
play_sfx_wompus_caught: PROCEDURE
    IF sfx_current <> SFX_NONE THEN
        IF SFX_WOMPUS_CAUGHT_PRIORITY <= sfx_priority THEN
            RETURN
        END IF
    END IF

    sfx_current = SFX_WOMPUS_CAUGHT
    sfx_priority = SFX_WOMPUS_CAUGHT_PRIORITY
    sfx_frame = 0
    sfx_end_frame = WOMPUS_TUNE_FRAMES
    SOUND SOUND_NOISE_AND_MIX_REGISTER, SOUND_EXEC_NOISE, SOUND_MIX_ALL_TONES
    SOUND SOUND_CHANNEL_A, wompus_tune_a(0), WOMPUS_TUNE_VOLUME
    SOUND SOUND_CHANNEL_B, wompus_tune_b(0), WOMPUS_TUNE_VOLUME
    SOUND SOUND_CHANNEL_C,,0
END

'PROCEDURE wompus_tune_step: the catch tune's next frame (see update_sfx): the next note every WOMPUS_TUNE_NOTE_FRAMES
'   frames, then the last one held, getting quieter each frame (tmp1 is the note, then the volume)
wompus_tune_step:   PROCEDURE
    IF sfx_frame < (WOMPUS_TUNE_NOTES - 1) * WOMPUS_TUNE_NOTE_FRAMES THEN
        IF sfx_frame % WOMPUS_TUNE_NOTE_FRAMES = 0 THEN
            tmp1 = sfx_frame / WOMPUS_TUNE_NOTE_FRAMES
            SOUND SOUND_CHANNEL_A, wompus_tune_a(tmp1), WOMPUS_TUNE_VOLUME
            SOUND SOUND_CHANNEL_B, wompus_tune_b(tmp1), WOMPUS_TUNE_VOLUME
        END IF
    ELSE
        tmp1 = WOMPUS_TUNE_VOLUME - (sfx_frame - (WOMPUS_TUNE_NOTES - 1) * WOMPUS_TUNE_NOTE_FRAMES)
        SOUND SOUND_CHANNEL_A, wompus_tune_a(WOMPUS_TUNE_NOTES - 1), tmp1
        SOUND SOUND_CHANNEL_B, wompus_tune_b(WOMPUS_TUNE_NOTES - 1), tmp1
    END IF
END

'PROCEDURE play_sfx_click: starts the key click (the same sound as play_sound_click), in the background like the other
'   effects, so the game doesn't stop for it: for a keypad key pressed in the game. the original's header asks the EXEC
'   to click for key presses (its key-click flag, at $500C)
play_sfx_click: PROCEDURE
    IF sfx_current <> SFX_NONE THEN
        IF SFX_CLICK_PRIORITY <= sfx_priority THEN
            RETURN
        END IF
    END IF

    sfx_current = SFX_CLICK
    sfx_priority = SFX_CLICK_PRIORITY
    sfx_frame = 0
    sfx_end_frame = SOUND_CLICK_FRAMES
    SOUND SOUND_NOISE_AND_MIX_REGISTER, SOUND_EXEC_NOISE, SOUND_MIX_TONE_A_ONLY
    SOUND SOUND_CHANNEL_A, SOUND_CLICK_TONE_A, SOUND_ENVELOPE_ENABLE
    SOUND SOUND_CHANNEL_ENVELOPE, SOUND_CLICK_ENVELOPE, SOUND_CLICK_ENVELOPE_SHAPE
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
    ELSEIF sfx_current = SFX_FISH THEN
        GOSUB fish_sfx_step
    ELSEIF sfx_current = SFX_UPGRADE THEN
        GOSUB upgrade_sfx_step
    ELSEIF sfx_current = SFX_WOMPUS_CLICK THEN
        IF sfx_frame % WOMPUS_SONG_NOTE_FRAMES = 0 THEN
            GOSUB wompus_song_note 'the next note
        END IF
    ELSEIF sfx_current = SFX_WOMPUS_CAUGHT THEN
        GOSUB wompus_tune_step
    ELSEIF sfx_current = SFX_SMITE OR sfx_current = SFX_SINK THEN
        IF sfx_frame = 1 THEN 'smite and sink: only the noise changes, once, after the first frame
            SOUND SOUND_NOISE_AND_MIX_REGISTER, SFX_SMITE_SINK_NOISE, SFX_MIX_ALL_ON
        END IF
    END IF
    'razz, click, and fishing with its tones held: nothing changes until it stops
END
