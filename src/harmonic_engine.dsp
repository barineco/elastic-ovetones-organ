// Harmonic Engine - Additive synthesis with Elastic Overtone support
// EO replaces octave ratio 2.0 with x = 1.9725786270914

import("stdfaust.lib");

EO_RATIO = 1.9725786270914;

// harmonic
standard_harmonic(n) = n + 1;
eo_harmonic(n) = floor((n + 2) / 2) + floor((n + 1) / 2) * (EO_RATIO - 1);

get_harmonic_ratio(n, use_eo) = select2(use_eo, standard_harmonic(n), eo_harmonic(n));
eo_transform(r) = pow(EO_RATIO, log(max(0.001, r)) / log(2));
harmonic_freq(fundamental, ratio, use_eo) = fundamental * select2(use_eo, ratio, eo_transform(ratio));

// single harmonic osc with loudness compensation
single_harmonic_osc(f, amp, env) = os.osc(safe_freq) * amp * env * equal_loudness_gain(safe_freq)
with {
    safe_freq = max(20, min(f, ma.SR/2 - 100));
};

// generate N harmonics
harmonic_bank(fundamental, amp_func, env, use_eo, n_harmonics) =
    sum(n, n_harmonics, single_harmonic_osc(fundamental * get_harmonic_ratio(n, use_eo), amp_func(n), env));

db2lin(db) = pow(10, db / 20);
lin2db(lin) = 20 * log10(max(0.00001, lin));

drawbar_to_linear(level) = select2(level > 0, 0, db2lin((level - 8) * 3));

// equal loudness compensation (ISO 226 approx)
equal_loudness_db(freq) = low_boost + sub_boost + mid_cut
with {
    f = max(20, min(freq, 20000));
    low_boost = select2(f < 200, 0, (200 - f) / 200 * 15);
    sub_boost = select2(f < 80, 0, (80 - f) / 60 * 9);
    mid_cut = select2((f > 1500) & (f < 5000), 0, -6 * sin((f - 1500) / 3500 * ma.PI));
};

equal_loudness_gain(freq) = db2lin(equal_loudness_db(freq));
