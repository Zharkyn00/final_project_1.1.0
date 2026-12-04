#!/usr/bin/env bash
# Prints every import that breaks the layer rules. Empty output = clean.
#
#   domain        -> may import core/ and other domains; never Flutter, http, data, presentation
#   data          -> may import core/ and domain; never presentation
#   presentation  -> may import core/, domain, other presentation; never data or http
#   core          -> never imports a feature
#   app/          -> the composition root; the only place that wires data to presentation
set -u
cd "$(dirname "$0")/.."

grep -rnE "import 'package:(flutter|http)/|/data/|/presentation/" lib/features/*/domain
grep -rnE "import 'package:http/|/data/" lib/features/*/presentation
grep -rnE "/presentation/" lib/features/*/data
grep -rn "features/" lib/core
grep -rnE "(^|[^a-zA-Z_.])print\(" lib
exit 0
