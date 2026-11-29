package main

import "core:fmt"
import ma "vendor:miniaudio"

SAMPLE_RATE :: 48000
DURATION    :: 2
FRAMES      :: SAMPLE_RATE * DURATION

main :: proc() {
	wave_config := ma.waveform_config_init(
		format     = .s16,
		channels   = 1,
		sampleRate = SAMPLE_RATE,
		type       = .sine,
		amplitude  = 0.25,
		frequency  = 440,
	)
	wave: ma.waveform
	init_result := ma.waveform_init(&wave_config, &wave)
	if init_result != .SUCCESS {
		fmt.eprintln("waveform_init:", init_result)
		return
	}
	defer ma.waveform_uninit(&wave)

	frames := make([]i16, FRAMES)
	defer delete(frames)

	read: u64
	read_result := ma.waveform_read_pcm_frames(&wave, raw_data(frames), FRAMES, &read)
	if read_result != .SUCCESS || read != FRAMES {
		fmt.eprintln("waveform read failed:", read_result, read)
		return
	}

	encoder_config := ma.encoder_config_init(.wav, .s16, 1, SAMPLE_RATE)
	encoder: ma.encoder
	encoder_result := ma.encoder_init_file("koans_tone.wav", &encoder_config, &encoder)
	if encoder_result != .SUCCESS {
		fmt.eprintln("encoder_init_file:", encoder_result)
		return
	}
	defer ma.encoder_uninit(&encoder)

	written: u64
	write_result := ma.encoder_write_pcm_frames(&encoder, raw_data(frames), FRAMES, &written)
	if write_result != .SUCCESS || written != FRAMES {
		fmt.eprintln("encoder_write_pcm_frames:", write_result, written)
		return
	}

	peak := f32(0)
	for sample in frames {
		peak = max(peak, abs(f32(sample) / 32768.0))
	}
	fmt.printf("wrote koans_tone.wav: %d frames @ %d Hz, peak %.2f\n", FRAMES, SAMPLE_RATE, peak)
}
