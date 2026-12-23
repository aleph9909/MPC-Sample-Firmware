// Vulgent Robot-16: fixed 16-band channel vocoder, independent of the host wrapper.
// MIT-licensed SDK primitives are supplied by the pinned public MPC SDK.
#pragma once
#include <array>
#include <algorithm>
#include <cmath>
#include <cstdint>
#include "dsp/biquad.h"
#include "dsp/oscillator.h"
#include "dsp/onepole.h"
#include "dsp/smoother.h"

namespace robot16 {

struct Parameters {
    float pitchHz = 130.8128f;
    int carrier = 0; // Saw, Pulse, Noise
    float mix = 1.0f;
    float attackMs = 5.0f;
    float releaseMs = 80.0f;
    float clarity = 0.65f;
    float level = 1.0f;
};

struct Stereo { float left; float right; };

class Vocoder {
public:
    static constexpr int bands = 16;
    void prepare(double sampleRate) noexcept {
        sr_ = std::isfinite(sampleRate) ? std::clamp(sampleRate, 8000.0, 192000.0) : 44100.0;
        // Log-spaced analysis and synthesis filters; same centres and Q.
        // Narrower than an octave, with overlapping responses for speech.
        const float high = std::min(8200.0f, static_cast<float>(sr_ * 0.40));
        const float ratio = high / 125.0f;
        for (int i = 0; i < bands; ++i) {
            const float frequency = 125.0f * std::pow(ratio, static_cast<float>(i) / (bands - 1));
            const auto coeff = mpc::dsp::BiquadCoeffs::bandpass(sr_, frequency, 3.0f);
            bank_[i].analysis.setCoeffs(coeff);
            bank_[i].synthesis.setCoeffs(coeff);
            // Mild upper-band compensation for the falling oscillator spectrum.
            bank_[i].gain = std::min(2.0f, std::sqrt(frequency / 450.0f));
        }
        saw_.setSampleRate(sr_);
        pulse_.setSampleRate(sr_);
        saw_.setWave(mpc::dsp::Wave::Saw);
        pulse_.setWave(mpc::dsp::Wave::Square);
        pulse_.setPulseWidth(0.38f);
        noiseHigh_.setCutoff(2200.0f, sr_);
        inputHigh_.setCutoff(75.0f, sr_);
        wetDC_.prepare(sr_, 15.0f);
        for (auto* smoother : {&pitch_, &mix_, &clarity_, &pulseMix_, &noiseMix_, &level_})
            smoother->setTime(12.0f, sr_);
        reset(Parameters{});
    }

    void reset(const Parameters& p) noexcept {
        for (auto& band : bank_) {
            band.analysis.reset();
            band.synthesis.reset();
            band.envelope = 0.0f;
        }
        saw_.resetPhase();
        pulse_.resetPhase();
        inputHigh_.reset();
        noiseHigh_.reset();
        wetDC_.reset();
        seed_ = 0xC0FFEE01u;
        pitch_.snap(bounded(p.pitchHz, 65.406f, 523.252f, 130.8128f));
        mix_.snap(bounded(p.mix, 0.0f, 1.0f, 1.0f));
        clarity_.snap(bounded(p.clarity, 0.0f, 1.0f, 0.65f));
        pulseMix_.snap(p.carrier == 1 ? 1.0f : 0.0f);
        noiseMix_.snap(p.carrier == 2 ? 1.0f : 0.0f);
        level_.snap(bounded(p.level, 0.0f, 1.0f, 1.0f));
        setParameters(p);
    }

    // Once per audio block, not per sample; no allocations or state resets.
    void setParameters(const Parameters& p) noexcept {
        pitch_.setTarget(bounded(p.pitchHz, 65.406f, 523.252f, 130.8128f));
        mix_.setTarget(bounded(p.mix, 0.0f, 1.0f, 1.0f));
        clarity_.setTarget(bounded(p.clarity, 0.0f, 1.0f, 0.65f));
        pulseMix_.setTarget(p.carrier == 1 ? 1.0f : 0.0f);
        noiseMix_.setTarget(p.carrier == 2 ? 1.0f : 0.0f);
        level_.setTarget(bounded(p.level, 0.0f, 1.0f, 1.0f));
        const float attackMs = bounded(p.attackMs, 1.0f, 40.0f, 5.0f);
        const float releaseMs = bounded(p.releaseMs, 10.0f, 300.0f, 80.0f);
        if (attackMs != lastAttack_ || releaseMs != lastRelease_ || lastRate_ != sr_) {
            attack_ = 1.0f - std::exp(-1000.0f / (attackMs * static_cast<float>(sr_)));
            release_ = 1.0f - std::exp(-1000.0f / (releaseMs * static_cast<float>(sr_)));
            lastAttack_ = attackMs;
            lastRelease_ = releaseMs;
            lastRate_ = sr_;
        }
    }

    Stereo process(float left, float right) noexcept {
        // Preserve stereo dry headroom; classic single-carrier vocoder is mono-centred.
        // Guard unexpected non-finite input; bound only the vocoder analysis path to [-1,1].
        const float dryLeft = std::isfinite(left) ? left : 0.0f;
        const float dryRight = std::isfinite(right) ? right : 0.0f;
        const float analysisLeft = bounded(left, -1.0f, 1.0f, 0.0f);
        const float analysisRight = bounded(right, -1.0f, 1.0f, 0.0f);
        const float speech = inputHigh_.process(0.5f * (analysisLeft + analysisRight));
        const float hz = pitch_.process();
        saw_.setFrequency(hz);
        pulse_.setFrequency(hz);
        const float saw = saw_.process();
        const float pulse = pulse_.process();
        const float pulseAmount = pulseMix_.process();
        const float noiseAmount = noiseMix_.process();
        const float pitched = saw + (pulse - saw) * pulseAmount;
        const float noise = whiteNoise();
        const float brightness = clarity_.process();
        // Clarity introduces high-passed noise into the carrier, restoring sibilants
        // without mixing unprocessed speech. Silence remains silent.
        const float highNoise = noiseHigh_.process(noise);
        const float consonants = 0.55f * brightness * highNoise;
        const float noiseCarrier = noise + 0.40f * brightness * (highNoise - noise);
        const float carrier = (pitched + consonants) * (1.0f - noiseAmount)
                            + noiseCarrier * noiseAmount;

        float wet = 0.0f;
        for (auto& band : bank_) {
            const float magnitude = std::fabs(band.analysis.process(speech));
            const float speed = magnitude > band.envelope ? attack_ : release_;
            band.envelope += speed * (magnitude - band.envelope);
            if (band.envelope < 1.0e-12f) band.envelope = 0.0f;
            const float filteredCarrier = band.synthesis.process(carrier);
            wet += band.gain * band.envelope * filteredCarrier;
        }
        // Soft-limit only the wet signal, retaining dry transparency and headroom.
        const float boosted = 6.0f * wetDC_.process(wet);
        wet = 0.72f * boosted / (1.0f + std::fabs(boosted));
        const float mix = mix_.process();
        const float gain = level_.process();
        return {
            mixChannel(dryLeft, wet, mix, gain),
            mixChannel(dryRight, wet, mix, gain)
        };
    }

private:
    struct Band {
        mpc::dsp::Biquad analysis, synthesis;
        float envelope = 0.0f, gain = 1.0f;
    };
    static float bounded(float x, float lo, float hi, float fallback) noexcept {
        return std::isfinite(x) ? std::clamp(x, lo, hi) : fallback;
    }
    static float mixChannel(float dry, float wet, float mix, float gain) noexcept {
        constexpr float kMaxFinite = 3.402823466e+38f;
        const float blended = (mix >= 1.0f)
            ? wet
            : (dry * (1.0f - mix) + wet * mix);
        const float out = gain * blended;
        return std::isfinite(out) ? out : std::copysign(kMaxFinite, out);
    }
    float whiteNoise() noexcept {
        seed_ ^= seed_ << 13;
        seed_ ^= seed_ >> 17;
        seed_ ^= seed_ << 5;
        return static_cast<float>(seed_ >> 8) * (2.0f / 16777215.0f) - 1.0f;
    }
    std::array<Band, bands> bank_{};
    mpc::dsp::PolyBlepOsc saw_, pulse_;
    mpc::dsp::OnePoleHP inputHigh_, noiseHigh_;
    mpc::dsp::DCBlocker wetDC_;
    mpc::dsp::Smoother pitch_, mix_, clarity_, pulseMix_, noiseMix_, level_;
    double sr_ = 44100.0, lastRate_ = 0.0;
    float attack_ = 0.0f, release_ = 0.0f, lastAttack_ = -1.0f, lastRelease_ = -1.0f;
    std::uint32_t seed_ = 0xC0FFEE01u;
};

} // namespace robot16
