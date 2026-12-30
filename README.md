# SpinFake

Generate deterministic synthetic test data (names, emails, URLs, text, UUIDs, numbers, and dates) — a CRuby and [Spinel](https://github.com/rubyspins/spinel) replacement for `faker` with compiled-in wordlists and zero runtime dependencies.

```ruby
# Gemfile: gem "spin-fake"
require "spin_fake"

fake = SpinFake.new(seed: 1234)
fake.name          # => "Kaito Rivera"
fake.first_name    # => "Mei"
fake.email         # => "emma.lee@example.org"
fake.username      # => "omar_clark_52"
fake.url           # => "https://example.org/docs/solar-valley"
fake.sentence      # => "Green road gathers near the quiet meadow."
fake.paragraph(sentences: 3)
fake.uuid          # => "97487e28-05b7-46ef-a298-3409f5eb04a0"
fake.date(from: Date.new(2025, 1, 1), to: Date.new(2026, 12, 31))
fake.integer(1..100)
fake.sample(%w[draft published archived])
fake.unique(:email) { fake.email }

SpinFake.seed!(42)
SpinFake.email
```

`SpinFake.new` without a seed picks one: print `fake.seed` when a test fails, and pass it to get the same data again. `SpinFake.email` and the other module methods start from seed 1 until `seed!` is called. Give each thread its own `SpinFake.new`. A new release may give other values for a seed.

## Features

- **Identical across runtimes:** backed by a pure-Ruby Xoshiro128++ PRNG (`SpinFake::Rng`) so the same `seed:` produces byte-for-byte identical outputs on CRuby and native Spinel binaries.
- **No YAML or I/O at boot:** all wordlists are compact, frozen Ruby arrays compiled into the binary.
- **Safe test addresses:** emails and URLs use RFC 2606 reserved domains (`example.com`, `example.org`, `example.test`), and `ipv4` uses RFC 5737 test prefixes (`192.0.2.x`, `198.51.100.x`, `203.0.113.x`).
- **Generators:** person (`first_name`, `last_name`, `name`, `username`), internet (`domain`, `email`, `url`, `slug`, `ipv4`), text (`word`, `words`, `sentence`, `paragraph`), identifiers (`uuid`, `hex`, `alphanumeric`), numbers/collections (`integer` and `float` for a range with both ends, `boolean`, `sample`), and dates/times (`date`, `time`).
- **Uniqueness guard:** `unique(key, max_retries: 100) { ... }` tracks seen values per key and raises `SpinFake::UniqueRetryLimitError` when exhausted (`clear_unique!` resets it). Use it where a column is unique: there are about 7,000 different emails. Pairs cleanly with `spin-mill` without shared global state.

## Scope

In 0.1.0: deterministic seeded `SpinFake::Generator`, module-level facade (`SpinFake.seed!`), compiled-in English/international wordlists, core generators, and `unique`.

Left out: pop-culture namespaces, multi-megabyte YAML locale bundles, and `method_missing` generator dispatch.

## Verify

```sh
bundle install
./bin/verify --index
./bin/lint
./bin/strict
```

## License

MIT — see [LICENSE](LICENSE).
