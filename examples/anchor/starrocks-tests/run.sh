#!/bin/bash
# Runs the StarRocks tests, on the host of a StarRocks server with the MySQL client (see server.sh), from examples/anchor
# or from a copy of its golden/starrocks-* and starrocks-tests folders (tools/starrocks-tests.ps1 makes one in a codespace):
#
#   bash starrocks-tests/run.sh [suite ...]
#
# The suites are those of the PostgreSQL and Snowflake tests, with the same rows and the same expectations, written for
# StarRocks: perspectives-uni, -bi and -crt (models starrocks-distinct, -bi and -crt), keys-uni, -bi and -crt (starrocks-keys
# and its -bi and -crt), integrity-bi and -crt (starrocks-flags-bi and -crt), decisive-crt (starrocks-distinct-crt), and
# deploy, which deploys every starrocks-* model. Without a suite, all of them run.
#
# For each suite the server is emptied (every database but the system ones is dropped), the model's golden SQL is run, then
# the suite's script, in one session, so that the variables it sets last; a check is a row of PASS or FAIL, the test and
# what was shown. Then every view is queried once. An error counts as a failure. The models with the original naming
# (plain) are KNOWN to fail to deploy, as on every database: two attributes of one anchor on the same knot give a
# perspective two columns of one name. It prints every check and exits 1 if one failed.
#
# The server is 127.0.0.1:9030 as root, unless SR_HOST, SR_PORT or SR_USER say otherwise.
cd "$(dirname "$0")/.."
M="mysql -h ${SR_HOST:-127.0.0.1} -P ${SR_PORT:-9030} -u ${SR_USER:-root} -N -B"
declare -A MODEL=(
    [perspectives-uni]=distinct [perspectives-bi]=distinct-bi [perspectives-crt]=distinct-crt
    [keys-uni]=keys [keys-bi]=keys-bi [keys-crt]=keys-crt
    [integrity-bi]=flags-bi [integrity-crt]=flags-crt [decisive-crt]=distinct-crt
)
SUITES="${*:-perspectives-uni perspectives-bi perspectives-crt keys-uni keys-bi keys-crt integrity-bi integrity-crt decisive-crt deploy}"
passed=0; failed=0
report() { # result, test, detail
    if [ "$1" = PASS ]; then passed=$((passed + 1)); echo "PASS  $2"; else failed=$((failed + 1)); echo "FAIL  $2${3:+: $3}"; fi
}
userdbs() { $M -e "SHOW DATABASES" | grep -vE '^(_statistics_|information_schema|sys)$'; }
empty() { for db in $(userdbs); do $M -e "DROP DATABASE \`$db\` FORCE"; done; }
deploy() { # model: runs its golden SQL, and prints the errors
    $M --force < "golden/starrocks-$1/_full.sql" 2>&1 | grep ERROR
}
compile() { # suite: queries every view
    local views=0 bad=0
    for db in $(userdbs); do
        for v in $($M -e "SELECT table_name FROM information_schema.tables WHERE table_schema = '$db' AND table_type = 'VIEW'"); do
            views=$((views + 1))
            r=$($M -e "SELECT count(*) FROM \`$db\`.\`$v\`" 2>&1)
            if echo "$r" | grep -q ERROR; then bad=$((bad + 1)); report FAIL "$1: compile: $db.$v" "$(echo "$r" | head -1 | cut -c1-200)"; fi
        done
    done
    if [ $bad = 0 ]; then report PASS "$1: compile: every view runs ($views)"; fi
}
for suite in $SUITES; do
    echo "=== $suite"
    if [ "$suite" = deploy ]; then
        for f in golden/starrocks-*/_full.sql; do
            model=$(basename "$(dirname "$f")"); model=${model#starrocks-}
            empty
            errors=$(deploy "$model")
            if [ -z "$errors" ]; then report PASS "deploy: starrocks-$model"
            elif [[ $model == plain* ]]; then echo "KNOWN deploy: starrocks-$model ($(echo "$errors" | wc -l) errors, the original naming)"
            else report FAIL "deploy: starrocks-$model" "$(echo "$errors" | head -1 | cut -c1-200)"; fi
        done
        continue
    fi
    model=${MODEL[$suite]}
    if [ -z "$model" ] || [ ! -f "starrocks-tests/$suite.sql" ]; then report FAIL "$suite" "no such suite"; continue; fi
    empty
    errors=$(deploy "$model")
    if [ -n "$errors" ]; then report FAIL "$suite: deploy starrocks-$model" "$(echo "$errors" | head -1 | cut -c1-200)"; continue; fi
    while IFS=$'\t' read -r result test shown; do
        case "$result" in
            PASS) report PASS "$suite: $test" ;;
            FAIL) report FAIL "$suite: $test" "shown: $shown" ;;
            ERROR*) report FAIL "$suite: an error" "$(echo "$result $test $shown" | cut -c1-300)" ;;
        esac
    done < <((echo "SET enable_rbo_table_prune = true; SET enable_cbo_table_prune = true;"; cat "starrocks-tests/$suite.sql") | $M --force 2>&1)
    compile "$suite"
done
echo "=== $passed passed, $failed failed"
[ $failed = 0 ]
