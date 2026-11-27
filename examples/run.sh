#!/bin/sh
# Made-up addresses on example domains, for illustration only.
set -e
cd "$(dirname "$0")/.."
ruby bin/email-bounce-sorter examples/bounces.csv --sent 500
ruby bin/email-bounce-sorter examples/bounces.csv --sent 500 --soft-limit 2
