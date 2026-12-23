// Vulgent Robot-16 v0.1.0 — fixed-band robotic voice effect.
// Input -> sixteen analysis BPFs -> envelope followers.
// Internal saw/pulse/noise -> matching synthesis BPFs -> envelopes -> wet mix.
#include "mpc_plugin.h"
#include "Vocoder.h"

class Robot16 final : public mpc::Plugin {
public:
    enum Params { kLevel, kPitch, kCarrier, kMix, kAttack, kRelease, kClarity, kCount };

    static mpc::PluginInfo makeInfo() {
        mpc::PluginInfo i;
        i.name = "Robot-16";
        i.vendor = "Vulgent";
        i.uniqueId = MPC_FOURCC('V','m','E','H');
        i.version = 100; // 0.1.0
        i.isInstrument = false;
        i.numInputs = 2;
        i.numOutputs = 2;
        i.tailSamples = 44100 * 4; // conservative envelope release tail
        return i;
    }

    Robot16() : mpc::Plugin(makeInfo()) {
        using namespace mpc;
        // Level is harmless under the host's parameter-0 nudge and is not on Sample knobs.
        addParam(floatParam("level", "Level", 0.0f, 100.0f, 100.0f, "%", 0));
        addParam(intParam("pitch", "Pitch", 36, 72, 48));
        addParam(choiceParam("carrier", "Carrier", {"Saw", "Pulse", "Noise"}, 0));
        addParam(floatParam("mix", "Mix", 0.0f, 100.0f, 100.0f, "%", 0));
        addParam(logParam("attack", "Attack", 1.0f, 40.0f, 5.0f, "ms", 0));
        addParam(logParam("release", "Release", 10.0f, 300.0f, 80.0f, "ms", 0));
        addParam(floatParam("clarity", "Clarity", 0.0f, 100.0f, 65.0f, "%", 0));
        auto program = [this](const char* name, std::initializer_list<std::pair<int, float>> overrides) {
            std::vector<float> v(static_cast<size_t>(numParams()));
            for (int i = 0; i < numParams(); ++i) v[static_cast<size_t>(i)] = param(i).def;
            for (auto o : overrides) v[static_cast<size_t>(o.first)] = o.second;
            addProgram(name, std::move(v));
        };
        program("Robot Voice", {});
        program("Electro Pulse", {{kCarrier, 1}, {kPitch, 43}, {kAttack, 3}, {kRelease, 55}, {kClarity, 75}});
        program("Metal Whisper", {{kCarrier, 2}, {kAttack, 2}, {kRelease, 35}, {kClarity, 80}});
        program("High Machine", {{kPitch, 60}, {kAttack, 8}, {kRelease, 110}, {kClarity, 55}});
    }

    void prepare(double sampleRate, int /*maxBlockSize*/) override {
        dsp_.prepare(sampleRate);
        dsp_.reset(parameters());
    }
    void reset() override { dsp_.reset(parameters()); }

    bool formatValue(int index, float plainValue, std::string& out) override {
        if (index != kPitch) return false;
        const int n = std::clamp(static_cast<int>(std::lround(plainValue)), 36, 72);
        static const char* names[] = {"C","C#","D","D#","E","F","F#","G","G#","A","A#","B"};
        out = std::string(names[n % 12]) + std::to_string(n / 12 - 1);
        return true;
    }

    void process(mpc::ProcessContext& ctx) override {
        dsp_.setParameters(parameters());
        const float* left = ctx.numInputs > 0 ? ctx.inputs[0] : nullptr;
        const float* right = ctx.numInputs > 1 ? ctx.inputs[1] : left;
        float* outL = ctx.numOutputs > 0 ? ctx.outputs[0] : nullptr;
        float* outR = ctx.numOutputs > 1 ? ctx.outputs[1] : nullptr;
        for (int n = 0; n < ctx.numFrames; ++n) {
            // Read both channels before either write: MPC processes in-place.
            const float l = left ? left[n] : 0.0f;
            const float r = right ? right[n] : l;
            const auto out = dsp_.process(l, r);
            if (outL) outL[n] = out.left;
            if (outR) outR[n] = out.right;
        }
    }
private:
    robot16::Parameters parameters() const {
        robot16::Parameters p;
        p.pitchHz = mpc::noteToHz(static_cast<float>(getInt(kPitch)));
        p.carrier = getInt(kCarrier);
        p.mix = get(kMix) * 0.01f;
        p.attackMs = get(kAttack);
        p.releaseMs = get(kRelease);
        p.clarity = get(kClarity) * 0.01f;
        p.level = get(kLevel) * 0.01f;
        return p;
    }
    robot16::Vocoder dsp_;
};
MPC_PLUGIN_ENTRY(Robot16)
