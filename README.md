# ICM Anomaly Detector

A read-only Ruby tool that checks InfoWorks ICM network data for problems
(missing levels, pipes below manhole floors, backfalls, disconnected nodes)
and writes a CSV report. It never changes the network.

## Rules
| Rule | Checks |
| --- | --- |
| ground_level_present | ... |

## Results
Every check gives pass, finding or not evaluated (data missing, so it could not check).

## Running it
- Offline: `ruby try_rules.rb` (test network) and `ruby anomaly_rules_test.rb` (tests)
- In ICM: Network > Run Ruby script... > icm_audit.rb
- From the command line: `ICMExchange icm_exchange_audit.rb <network ID>`

## Files
...

## Adding a rule
1. Write tests in anomaly_rules_test.rb
2. Write the rule in anomaly_rules.rb
3. Add it to run_all_checks in audit.rb
4. Add any new ICM field to REQUIRED_FIELDS in icm_adapter.rb