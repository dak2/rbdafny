# RbDafny

Verify Dafny contracts from Ruby and inspect diagnostics.

## Setup

Use Ruby 3.1 or later on a Unix-like system. Install Dafny separately.
Put `dafny` on your PATH or set `DAFNY` to the executable path.
Tested with Dafny 4.11.0.

```sh
gem build rbdafny.gemspec
gem install --local rbdafny-0.1.0.pre.gem
```

## Verify a contract

```ruby
require "rbdafny"

result = RbDafny.verify("method Test() { assert false; }", timeout: 30)
p result.status # :unverified
puts result.output unless result.success?

p RbDafny.verify_file("examples/booking.dfy").status # :verified
```

Use `verify_file` for files with relative includes. The default timeout is
60 seconds. The `output` field contains diagnostics.

## Explore the booking example

```sh
rbdafny examples/booking.dfy
```

Given an available room, the booking operation must preserve all existing
bookings, mark that room as occupied and increase the occupied count by one.
Remove the precondition to see why the count could stay unchanged.

| Status | Meaning | CLI exit code |
| --- | --- | --- |
| verified | At least one verification succeeded with no errors | 0 |
| unverified | Dafny could not establish a proof | 1 |
| inconclusive | No checks ran or the success summary was missing | 2 |
| error | Invalid input or execution failure | 2 |
| timeout | The time limit expired | 2 |

Only `verified` returns true from `success?`. An unverified contract may
require additional proof hints.

## Tests

Install Minitest and run `ruby -Ilib test/rbdafny_test.rb` with Dafny configured.
