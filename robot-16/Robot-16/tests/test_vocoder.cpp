// Standalone DSP regression test; no hardware or host simulator required.
#include "Vocoder.h"
#include <cassert>
#include <cmath>
#include <iostream>
#include <limits>
#include <vector>

constexpr double sr = 44100.0;
constexpr double tau = 6.283185307179586;

static double energy(const std::vector<float>& samples, double frequency) {
    double c = 0, s = 0;
    for (std::size_t i = 0; i < samples.size(); ++i) {
        // Hann-windowed tone measurement.
        const double w = 0.5 - 0.5 * std::cos(tau * i / (samples.size() - 1));
        c += samples[i] * w * std::cos(tau * frequency * i / sr);
        s += samples[i] * w * std::sin(tau * frequency * i / sr);
    }
    return c*c + s*s;
}

static std::vector<float> pitchRender(float hz, int mode) {
    robot16::Vocoder v; v.prepare(sr);
    robot16::Parameters p; p.pitchHz = hz; p.carrier = mode; p.clarity = 0;
    v.reset(p);
    std::vector<float> out; out.reserve(22050);
    for (int i=0; i<44100; ++i) {
        // Stable, broadband multi-tone modulator. Each carrier should impart its own pitch.
        const float x = 0.17f * (std::sin(tau*260*i/sr)+std::sin(tau*650*i/sr)+
                                 std::sin(tau*1200*i/sr)+std::sin(tau*2400*i/sr));
        auto o=v.process(x,x);
        assert(std::isfinite(o.left)&&std::isfinite(o.right));
        assert(std::fabs(o.left)<=0.721f);
        assert(o.left==o.right);
        if(i>=22050) out.push_back(o.left);
    }
    return out;
}

int main() {
    robot16::Vocoder v; robot16::Parameters p;
    // Exact dry pass-through, including unequal stereo channels.
    v.prepare(sr); p.mix=0; v.reset(p);
    for(int i=0;i<256;++i) {auto o=v.process(0.3f,-0.4f);assert(o.left==0.3f&&o.right==-0.4f);}
    std::cout << "PASS: zero mix dry stereo transparency\n";
    // Dry keeps headroom above full scale; only the wet analysis input is bounded.
    v.reset(p);
    for(int i=0;i<256;++i) {auto o=v.process(1.5f,-1.25f);assert(o.left==1.5f&&o.right==-1.25f);}
    p.mix=0.5f; v.reset(p);
    for(int i=0;i<4410;++i) {auto o=v.process(1.5f,-1.25f);assert(std::isfinite(o.left)&&std::isfinite(o.right));}
    p.mix=0;
    std::cout << "PASS: dry path preserves above-unity input\n";
    // Full wet cannot self-oscillate without input, for any carrier.
    p.mix=1;
    for(int mode=0;mode<3;++mode){
        p.carrier=mode;v.reset(p);
        for(int i=0;i<44100;++i){auto o=v.process(0,0);assert(o.left==0 && o.right==0);}
    }
    std::cout << "PASS: silence for all carriers\n";
    // Fundamental pitch must follow the knob, not the modulator frequency.
    auto a=pitchRender(220,0), b=pitchRender(330,0);
    const double a220=energy(a,220),a330=energy(a,330),b330=energy(b,330),b220=energy(b,220);
    assert(a220>100*a330);assert(b330>100*b220);
    std::cout << "PASS: internal pitch follows 220/330 Hz with >20 dB separation\n";
    auto pulse=pitchRender(220,1); auto noise=pitchRender(220,2);
    double d1=0,d2=0,noiseEnergy=0;
    for(size_t i=0;i<a.size();++i){d1+=std::pow(a[i]-pulse[i],2);d2+=std::pow(a[i]-noise[i],2);noiseEnergy+=noise[i]*noise[i];}
    assert(d1>1&&d2>1&&noiseEnergy>1);
    std::cout << "PASS: saw, pulse and noise carriers produce distinct non-silent audio\n";
    // Exercise all modes, controls, and sample rates; reset must clear history.
    for (double rate : {32000.,44100.,48000.,96000.}) {
        v.prepare(rate);
        for(int mode=0;mode<3;++mode) {
            p=robot16::Parameters{};p.carrier=mode;p.attackMs=1; p.releaseMs=300; p.clarity=1;
            v.reset(p);
            for(int i=0;i<static_cast<int>(rate);++i) {
                if(i%128==0){p.pitchHz=(i%256)?65.5f:520.0f;p.mix=(i%256)?1.0f:0.0f;v.setParameters(p);}
                auto o = v.process(std::sin(tau*300*i/rate),std::sin(tau*440*i/rate));
                assert(std::isfinite(o.left)&&std::isfinite(o.right));
                assert(std::fabs(o.left)<=1.00001f && std::fabs(o.right)<=1.00001f);
            }
            v.reset(p);auto o=v.process(0,0);assert(o.left==0&&o.right==0);
        }
    }
    std::cout << "PASS: 4 sample rates, parameter sweeps, bounded output and reset\n";
    v.prepare(sr);p=robot16::Parameters{};v.reset(p);
    p.releaseMs=300;v.setParameters(p);
    for(int i=0;i<22050;++i)v.process(0.8f*std::sin(tau*400*i/sr),0.8f*std::sin(tau*400*i/sr));
    float tail=0;
    for(int i=0;i<4*44100;++i){auto o=v.process(0,0);if(i>3.9*sr)tail=std::max(tail,std::fabs(o.left));}
    assert(tail<1e-4f);std::cout<<"PASS: longest release settles below -80 dBFS within 4 seconds\n";
    auto o=v.process(std::numeric_limits<float>::quiet_NaN(),std::numeric_limits<float>::infinity());
    assert(std::isfinite(o.left)&&std::isfinite(o.right));
    std::cout << "PASS: nonfinite input handled\n";
}
