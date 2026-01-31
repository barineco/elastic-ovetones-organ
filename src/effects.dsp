// Effects Module - Reverb, Tremolo, Vibrato, Leslie, Chorus

import("stdfaust.lib");

//=============================================================================
// Reverb
//=============================================================================
reverb_wet = hslider("h:[5]Reverb/[0]Wet[style:knob]", 0.3, 0, 1, 0.01);
reverb_predelay = hslider("h:[5]Reverb/[1]Pre-Delay[unit:ms][style:knob]", 20, 0, 200, 1);
reverb_time = hslider("h:[5]Reverb/[2]Time[unit:s][style:knob]", 4.0, 0.1, 30.0, 0.1);
reverb_damp = hslider("h:[5]Reverb/[3]Damp[style:knob]", 0.3, 0, 1, 0.01);
reverb_size = hslider("h:[5]Reverb/[4]Size[style:knob]", 2.0, 0.5, 5.0, 0.1);
reverb_diff = hslider("h:[5]Reverb/[5]Diffusion[style:knob]", 0.7, 0, 1, 0.01);
reverb_mod_depth = hslider("h:[5]Reverb/[6]Mod Depth[style:knob]", 0.1, 0, 1, 0.01);
reverb_mod_freq = hslider("h:[5]Reverb/[7]Mod Freq[unit:Hz][style:knob]", 2.0, 0.1, 10.0, 0.1);

predelay_samples = reverb_predelay * 0.001 * ma.SR;
predelay_line = de.delay(16384, predelay_samples);

jpverb_core = re.jpverb(
    reverb_time, reverb_damp, reverb_size, reverb_diff,
    reverb_mod_depth, reverb_mod_freq,
    1.0, 1.0, 0.7,  // low/mid/high multipliers
    200, 4000       // crossover frequencies
);

reverb_fx = _,_ <: (predelay_line, predelay_line : jpverb_core : _*reverb_wet, _*reverb_wet), (_*(1-reverb_wet), _*(1-reverb_wet)) :> _,_;

//=============================================================================
// Tremolo (Amp Mod)
//=============================================================================
tremolo_on = checkbox("h:[6]Tremolo/[0]Enable");
tremolo_rate = hslider("h:[6]Tremolo/[1]Rate[unit:Hz][style:knob]", 6.0, 0.5, 12.0, 0.1);
tremolo_depth = hslider("h:[6]Tremolo/[2]Depth[style:knob]", 0.3, 0, 1, 0.01);

tremolo_lfo = os.osc(tremolo_rate);

tremolo_fx(signal) = signal * (1 + select2(tremolo_on, 0, tremolo_lfo * tremolo_depth));
tremolo_stereo(L, R) = (tremolo_fx(L), tremolo_fx(R));

//=============================================================================
// Vibrato (Pitch Mod)
//=============================================================================
vibrato_on = checkbox("h:[7]Vibrato/[0]Enable");
vibrato_rate = hslider("h:[7]Vibrato/[1]Rate[unit:Hz][style:knob]", 5.5, 0.5, 12.0, 0.1);
vibrato_depth = hslider("h:[7]Vibrato/[2]Depth[style:knob]", 0.3, 0, 1, 0.01);

MAX_VIBRATO_DELAY = 0.005;
vibrato_lfo = os.osc(vibrato_rate);

vibrato_fx(signal) = de.fdelay(1024, delay_samples, signal)
with {
    base_delay = MAX_VIBRATO_DELAY / 2;
    mod_amount = select2(vibrato_on, 0, vibrato_depth * MAX_VIBRATO_DELAY / 2);
    delay_samples = (base_delay + vibrato_lfo * mod_amount) * ma.SR;
};

vibrato_stereo(L, R) = (vibrato_fx(L), vibrato_fx(R));

//=============================================================================
// Leslie (Rotary Speaker)
//=============================================================================
leslie_on = checkbox("h:[8]Leslie/[0]Enable");
leslie_speed = hslider("h:[8]Leslie/[1]Speed[style:menu{'Slow':0;'Fast':1}]", 0, 0, 1, 1);
leslie_depth = hslider("h:[8]Leslie/[2]Depth[style:knob]", 0.5, 0, 1, 0.01);

LESLIE_SLOW = 0.8;
LESLIE_FAST = 6.5;

leslie_fx(L, R) = (L_out, R_out)
with {
    rate = select2(leslie_speed, LESLIE_SLOW, LESLIE_FAST);
    lfo_L = os.osc(rate);
    lfo_R = os.oscp(rate, ma.PI/2);
    depth = select2(leslie_on, 0, leslie_depth);

    amp_mod_L = 1 + lfo_L * depth * 0.3;
    amp_mod_R = 1 + lfo_R * depth * 0.3;

    delay_mod = depth * 0.002;
    L_out = de.fdelay(512, (0.002 + lfo_L * delay_mod) * ma.SR, L) * amp_mod_L;
    R_out = de.fdelay(512, (0.002 + lfo_R * delay_mod) * ma.SR, R) * amp_mod_R;
};

//=============================================================================
// Chorus
//=============================================================================
chorus_on = checkbox("h:[9]Chorus/[0]Enable");
chorus_rate = hslider("h:[9]Chorus/[1]Rate[unit:Hz][style:knob]", 1.5, 0.1, 5.0, 0.1);
chorus_depth = hslider("h:[9]Chorus/[2]Depth[style:knob]", 0.3, 0, 1, 0.01);
chorus_mix = hslider("h:[9]Chorus/[3]Mix[style:knob]", 0.3, 0, 1, 0.01);

CHORUS_BASE_DELAY = 0.015;
CHORUS_MOD_DEPTH = 0.005;

chorus_fx(L, R) = (L_out, R_out)
with {
    lfo1 = os.osc(chorus_rate);
    lfo2 = os.osc(chorus_rate * 1.1);
    depth = select2(chorus_on, 0, chorus_depth);

    L_chorus = de.fdelay(2048, (CHORUS_BASE_DELAY + lfo1 * CHORUS_MOD_DEPTH * depth) * ma.SR, L);
    R_chorus = de.fdelay(2048, (CHORUS_BASE_DELAY + lfo2 * CHORUS_MOD_DEPTH * depth) * ma.SR, R);

    mix = select2(chorus_on, 0, chorus_mix);
    L_out = L * (1 - mix) + L_chorus * mix;
    R_out = R * (1 - mix) + R_chorus * mix;
};

//=============================================================================
// Master Out
//=============================================================================
effect_chain(L, R) = (L, R) : vibrato_stereo : tremolo_stereo : leslie_fx : chorus_fx : reverb_fx;

master_volume = hslider("h:[10]Master/Volume[style:knob]", 0.7, 0, 1, 0.01);
master_out(L, R) = (L * master_volume, R * master_volume);
