// Drawbar System

import("stdfaust.lib");
import("harmonic_engine.dsp");

N_STD_DRAWBARS = 9;
N_EXT_DRAWBARS = 4;
N_TOTAL_DRAWBARS = N_STD_DRAWBARS + N_EXT_DRAWBARS;

// Drawbar ratios (8' = 1.0 reference)
// Standard: 16'(0.5), 5-1/3'(1.5), 8'(1), 4'(2), 2-2/3'(3), 2'(4), 1-3/5'(5), 1-1/3'(6), 1'(8)
// Extended: 10-2/3'(0.75), 3-1/5'(2.5), 1-1/7'(7), 4/5'(10)
drawbar_ratio_table = waveform{
    0.5, 1.5, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 8.0,    // standard
    0.75, 2.5, 7.0, 10.0                            // extended
};

drawbar_ratio(n) = drawbar_ratio_table, int(max(0, min(n, N_TOTAL_DRAWBARS - 1))) : rdtable;

// UI Controls - low to high
drawbar_ui_00 = vslider("h:[1]Pipes/[00]16' (0.5)[tooltip:Sub-octave]", 8, 0, 8, 1);
drawbar_ui_01 = vslider("h:[1]Pipes/[01]10-2/3' (0.75)[tooltip:Sub-quint]", 0, 0, 8, 1);
drawbar_ui_02 = vslider("h:[1]Pipes/[02]8' (1)[tooltip:Fundamental]", 8, 0, 8, 1);
drawbar_ui_03 = vslider("h:[1]Pipes/[03]5-1/3' (1.5)[tooltip:Quint]", 0, 0, 8, 1);
drawbar_ui_04 = vslider("h:[1]Pipes/[04]4' (2)[tooltip:Octave]", 6, 0, 8, 1);
drawbar_ui_05 = vslider("h:[1]Pipes/[05]3-1/5' (2.5)[tooltip:Major 3rd + oct]", 0, 0, 8, 1);
drawbar_ui_06 = vslider("h:[1]Pipes/[06]2-2/3' (3)[tooltip:Twelfth]", 4, 0, 8, 1);
drawbar_ui_07 = vslider("h:[1]Pipes/[07]2' (4)[tooltip:2 Octaves]", 3, 0, 8, 1);
drawbar_ui_08 = vslider("h:[1]Pipes/[08]1-3/5' (5)[tooltip:Tierce]", 0, 0, 8, 1);
drawbar_ui_09 = vslider("h:[1]Pipes/[09]1-1/3' (6)[tooltip:Larigot]", 0, 0, 8, 1);
drawbar_ui_10 = vslider("h:[1]Pipes/[10]1-1/7' (7)[tooltip:7th harmonic]", 0, 0, 8, 1);
drawbar_ui_11 = vslider("h:[1]Pipes/[11]1' (8)[tooltip:3 Octaves]", 0, 0, 8, 1);
drawbar_ui_12 = vslider("h:[1]Pipes/[12]4/5' (10)[tooltip:10th harmonic]", 0, 0, 8, 1);

// Map ratio table index to UI slider
manual_drawbar_level(n) = ba.selectn(N_TOTAL_DRAWBARS, int(n),
    drawbar_ui_00, drawbar_ui_03, drawbar_ui_02, drawbar_ui_04,
    drawbar_ui_06, drawbar_ui_07, drawbar_ui_08, drawbar_ui_09,
    drawbar_ui_11, drawbar_ui_01, drawbar_ui_05, drawbar_ui_10, drawbar_ui_12
);

drawbar_level(n) = manual_drawbar_level(n);
drawbar_amp(n) = drawbar_to_linear(drawbar_level(n));

// Voice generator
drawbar_voice(fundamental, env, use_eo) =
    sum(n, N_TOTAL_DRAWBARS, single_harmonic_osc(partial_f(n), drawbar_amp(n), env))
with {
    partial_f(n) = fundamental * select2(use_eo, drawbar_ratio(n), eo_transform(drawbar_ratio(n)));
};

full_voice(fundamental, env, use_eo) = drawbar_voice(fundamental, env, use_eo) / sqrt(N_TOTAL_DRAWBARS);
