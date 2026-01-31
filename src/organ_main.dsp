// Elastic Overtones Organ
// Hammond-style drawbar organ with EO tuning support
// Based on: "Elastic overtones: an equal temperament 12 tone music system
// with perfect fifths" (https://arxiv.org/abs/2601.08074)

import("stdfaust.lib");
import("harmonic_engine.dsp");
import("drawbar_system.dsp");
import("stereo_imaging.dsp");
import("effects.dsp");

declare name "Elastic Overtones Organ";
declare author "barineco";
declare copyright "Copyright (c) 2025 barineco";
declare license "MIT";
declare version "1.0.0";
declare options "[midi:on][nvoices:32]";

//=============================================================================
// MIDI In
//=============================================================================
midi_freq = hslider("freq[hidden:1]", 440, 20, 8000, 0.01);
gain = hslider("gain[hidden:1]", 0.5, 0, 1, 0.01);
gate = button("gate[hidden:1]");

//=============================================================================
// EO Pitch Correction
//=============================================================================
eo_pitch_factor = log(EO_RATIO) / log(2);
freq_to_eo(f) = 440 * pow(f / 440, eo_pitch_factor);
freq = select2(eo_mode, midi_freq, freq_to_eo(midi_freq));

//=============================================================================
// Global Controls
//=============================================================================
eo_mode = hslider("h:[2]Tone/[0]EO Mode[style:menu{'Standard (2.0)':0;'Elastic Overtone (1.9726)':1}]", 1, 0, 1, 1);
hp_freq = hslider("h:[2]Tone/[1]HP[unit:Hz][style:knob]", 20, 20, 500, 1);
lp_freq = hslider("h:[2]Tone/[2]LP[unit:Hz][style:knob]", 20000, 200, 20000, 1);

hp_filter(sig) = fi.highpass(1, hp_freq, sig);
lp_filter(sig) = fi.lowpass(1, lp_freq, sig);

organ_style = hslider("h:[4]Settings/[0]Style[style:menu{'Hammond':0;'Pipe Organ':1}]", 0, 0, 1, 1);
base_attack = hslider("h:[4]Settings/[1]Attack[unit:ms][style:knob]", 10, 1, 500, 1) / 1000;
base_release = hslider("h:[4]Settings/[2]Release[unit:ms][style:knob]", 100, 10, 2000, 1) / 1000;
vel_sensitivity = hslider("h:[4]Settings/[3]Vel Sens[style:knob]", 0.5, 0, 1, 0.01);
voice_gain = hslider("h:[4]Settings/[4]Voice Gain[style:knob]", 0.8, 0, 1, 0.01);

//=============================================================================
// Frequency-Dependent Env (Pipe Organ Style)
//=============================================================================
pipe_attack_factor = 3000;
pipe_release_factor = 1500;

attack = select2(organ_style,
    base_attack,
    max(base_attack, min(0.5, base_attack + pipe_attack_factor / max(20, freq) / 1000))
);

release = select2(organ_style,
    base_release,
    max(base_release, min(2.0, base_release + pipe_release_factor / max(20, freq) / 1000))
);

velocity = (1 - vel_sensitivity) + gain * vel_sensitivity;
envelope = en.asr(attack, 1.0, release, gate);

//=============================================================================
// Per-Harmonic Stereo Voice Generator
//=============================================================================
drawbar_stereo(n, fundamental, env, use_eo) = harmonic_stereo(partial_freq, fundamental, signal)
with {
    ratio = drawbar_ratio(n);
    actual_ratio = select2(use_eo, ratio, eo_transform(ratio));
    partial_freq = fundamental * actual_ratio;
    signal = single_harmonic_osc(partial_freq, drawbar_amp(n), env);
};

organ_voice_stereo = (total_L / norm, total_R / norm)
with {
    drawbar_L = sum(n, N_TOTAL_DRAWBARS, drawbar_stereo(n, freq, envelope, eo_mode) : _, !);
    drawbar_R = sum(n, N_TOTAL_DRAWBARS, drawbar_stereo(n, freq, envelope, eo_mode) : !, _);
    total_L = drawbar_L * velocity * voice_gain;
    total_R = drawbar_R * velocity * voice_gain;
    norm = sqrt(N_TOTAL_DRAWBARS);
};

//=============================================================================
// Output
//=============================================================================
voice_output = organ_voice_stereo : (hp_filter, hp_filter) : (lp_filter, lp_filter);
process = voice_output;
effect = effect_chain : master_out;
