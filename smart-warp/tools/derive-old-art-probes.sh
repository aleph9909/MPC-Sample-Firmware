#!/bin/sh
# Derive the four boot-art probes used by make_public_package.py / verify-publiczip.py from an upstream Melodee checkout,
# so no fragment of Melodee's all-rights-reserved boot art is published here. Usage: derive-old-art-probes.sh MELODEE_GIT_DIR > old-art-probes.txt
# (upstream revision 3914525; lines 3 and 20 of the logo literal, 3 and 100 of the backdrop literal)
set -eu
d=${1:?Melodee git checkout}
git -C "$d" show 3914525:src/melodee/ui/boot_logo.cpp | grep -oE '"[A-Za-z0-9+/=]{100}"' | sed -n '3p;20p' | tr -d '"'
git -C "$d" show 3914525:src/melodee/ui/boot_backdrop.cpp | grep -oE '"[A-Za-z0-9+/=]{100}"' | sed -n '3p;100p' | tr -d '"'
