# Changelog

## 0.1.0

First release.

- Deterministic Xoshiro128++ PRNG (`SpinFake::Rng`) producing byte-for-byte identical outputs on CRuby and Spinel for a given `seed:`.
- Compiled-in frozen wordlists (`SpinFake::Data`) with RFC 2606 domains and RFC 5737 IPv4 prefixes (zero YAML or filesystem reads).
- `SpinFake::Generator` and module facade (`SpinFake.new`, `SpinFake.seed!`) covering person, internet, text, identifier (`uuid`, `hex`, `alphanumeric`), numeric/collection, date/time generators, and `unique(key, max_retries:)` / `clear_unique!`.
