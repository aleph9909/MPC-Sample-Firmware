// MPCwarp targeted check (VRTRX): the screen reader's first utterance names MPCwarp, and later ones behave as before.
#include "melodee/shell/screen_reader.h"
#include <cassert>
#include <cstdio>
int main() {
    using melodee::ScreenReader;
    ScreenReader r;
    ScreenReader::View v{"Play", "Track 1, kit", "", ""};
    assert(r.next(v, 0).empty());                         // debounced
    const std::string first = r.next(v, ScreenReader::debounce_ms + 1, "Hold power to quit");
    std::printf("first: %s\n", first.c_str());
    assert(first.rfind("MPCwarp.", 0) == 0);              // starts with the app's own name
    assert(first.find("Melodee") == std::string::npos);
    assert(first.find("Play.") != std::string::npos && first.find("Track 1, kit.") != std::string::npos);
    assert(r.next(v, 2000).empty());                      // nothing new: silent
    ScreenReader::View w{"Tune", "Track 1, kit", "", ""};
    r.next(w, 2100);
    const std::string second = r.next(w, 2100 + ScreenReader::debounce_ms + 1);
    std::printf("second: %s\n", second.c_str());
    assert(second.find("MPCwarp") == std::string::npos);  // the name only once, at the start
    assert(second.find("Tune.") != std::string::npos);
    std::puts("PASS screen reader");
}
