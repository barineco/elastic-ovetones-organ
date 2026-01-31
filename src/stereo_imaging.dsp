// Stereo Imaging - Per-harmonic positioning based on frequency

import("stdfaust.lib");

stereo_width = hslider("h:[3]Stereo/[0]Width[style:knob]", 0.8, 0, 1, 0.01);
stereo_mono_freq = hslider("h:[3]Stereo/[1]Mono Below[unit:Hz][style:knob]", 150, 50, 500, 1);
stereo_spread = hslider("h:[3]Stereo/[2]Spread[style:knob]", 1.0, 0, 2, 0.01);

// keyboard position panning
keyboard_pan(f) = max(-0.5, min(0.5, (log(max(20, f)) / log(2) - 8.03) / 5.0)) * stereo_width * stereo_spread;

// frequency-dependent stereo width
freq_stereo_width(partial_f) = width
with {
    f = max(20, partial_f);
    in_b1 = f < stereo_mono_freq;
    in_b2 = (f >= stereo_mono_freq) & (f < 400);
    t2 = (f - stereo_mono_freq) / max(1, 400 - stereo_mono_freq);
    in_b3 = (f >= 400) & (f < 1500);
    t3 = (f - 400) / 1100;
    in_b4 = f >= 1500;
    width = in_b1 * 0 + in_b2 * (0.5 * t2) + in_b3 * (0.5 + 0.35 * t3) + in_b4 * 1.0;
};

// per-harmonic stereo positioning (constant-power panning)
harmonic_stereo(partial_f, fundamental, signal) = (L, R)
with {
    pan = keyboard_pan(fundamental) * freq_stereo_width(partial_f);
    theta = (pan + 0.5) * ma.PI / 2;
    L = signal * cos(theta);
    R = signal * sin(theta);
};

stereo_width_control(L, R, width) = (mid + side * width, mid - side * width)
with {
    mid = (L + R) / 2;
    side = (L - R) / 2;
};
