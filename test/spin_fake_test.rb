require "spin_fake"

puts "version=#{SpinFake::VERSION}"

fake = SpinFake.new(seed: 1234)
puts "seed=#{fake.seed}"
puts "name=#{fake.name}"
puts "first_name=#{fake.first_name}"
puts "last_name=#{fake.last_name}"
puts "username=#{fake.username}"
puts "domain=#{fake.domain}"
puts "email=#{fake.email}"
puts "email_named=#{fake.email(name: "Kenji Sato")}"
puts "slug=#{fake.slug}"
puts "slug3=#{fake.slug(words: 3)}"
puts "url=#{fake.url}"
puts "url_custom=#{fake.url(path: "users/42")}"
puts "ipv4=#{fake.ipv4}"
puts "word=#{fake.word}"
puts "words=#{fake.words(4).join(",")}"
puts "sentence=#{fake.sentence}"
puts "sentence4=#{fake.sentence(words: 4)}"
puts "paragraph=#{fake.paragraph(sentences: 2)}"

uuid = fake.uuid
puts "uuid=#{uuid}"
puts "uuid_valid=#{/\A[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}\z/.match?(uuid)}"
puts "hex=#{fake.hex(12)}"
puts "alnum=#{fake.alphanumeric(10)}"
puts "int=#{fake.integer(1..100)}"
puts "int_excl=#{fake.integer(10...20)}"
puts "float=#{fake.float(1.0..5.0, decimals: 3)}"
puts "bools=#{Array.new(6) { fake.boolean }.join(",")}"
puts "sample=#{fake.sample(%w[draft published archived])}"
puts "date=#{fake.date(from: Date.new(2025, 1, 1), to: Date.new(2026, 12, 31))}"
puts "time=#{fake.time(from: Time.utc(2025, 1, 1), to: Time.utc(2025, 12, 31)).strftime("%Y-%m-%dT%H:%M:%SZ")}"

# Replayability check: fresh generator with same seed produces identical output
replay = SpinFake.new(seed: 1234)
puts "replay_same=#{replay.name == SpinFake.new(seed: 1234).name}"

# RFC 2606 domain invariant across 50 generated emails
rfc2606 = true
50.times do
  host = fake.email.split("@").last
  rfc2606 = false unless SpinFake::Data::DOMAINS.include?(host)
end
puts "rfc2606_all=#{rfc2606}"

# Unique guard: exhausts small pool cleanly and resets with clear_unique!
pool = %w[a b c]
seen = Array.new(3) { fake.unique(:letter) { fake.sample(pool) } }
puts "unique_pool=#{seen.sort.join(",")}"

exhausted = begin
  fake.unique(:letter, max_retries: 20) { fake.sample(pool) }
  "missed"
rescue SpinFake::UniqueRetryLimitError => e
  "#{e.class}:#{e.message}"
end
puts "unique_err=#{exhausted}"

fake.clear_unique!(:letter)
puts "unique_after_clear=#{pool.include?(fake.unique(:letter) { fake.sample(pool) })}"

# Module-level seeded facade (exercises all module delegates)
SpinFake.seed!(42)
puts "mod_email=#{SpinFake.email}"
puts "mod_uuid=#{SpinFake.uuid}"
puts "mod_all=#{[
  SpinFake.first_name, SpinFake.last_name, SpinFake.name, SpinFake.username,
  SpinFake.domain, SpinFake.slug, SpinFake.url, SpinFake.ipv4,
  SpinFake.word, SpinFake.words(2).join("/"), SpinFake.sentence(words: 3), SpinFake.paragraph(sentences: 1),
  SpinFake.hex(6), SpinFake.alphanumeric(6), SpinFake.integer(1..10), SpinFake.float(0.0..1.0, decimals: 2),
  SpinFake.boolean, SpinFake.sample(%w[x y]),
  SpinFake.date(from: Date.new(2025, 1, 1), to: Date.new(2025, 1, 10)),
  SpinFake.time(from: Time.utc(2025, 1, 1), to: Time.utc(2025, 1, 2)).strftime("%Y-%m-%dT%H:%M:%SZ"),
  SpinFake.unique(:mod_k) { "v1" }
].join("|")}"
SpinFake.clear_unique!(:mod_k)
SpinFake.seed!(42)
puts "mod_replay=#{SpinFake.email}"

# Negative seed, zero seed, and >32-bit integer range
neg = SpinFake.new(seed: -42)
zero = SpinFake.new(seed: 0)
puts "neg_seed=#{neg.seed}:#{neg.integer(0..10_000_000_000)}"
puts "zero_seed=#{zero.seed}:#{zero.first_name}"

# Argument guards
def arg_err
  yield
  "missed"
rescue ArgumentError => e
  e.message
end

puts "err_int_range=#{arg_err { fake.integer(10..5) }}"
puts "err_sample_empty=#{arg_err { fake.sample([]) }}"
puts "err_date_order=#{arg_err { fake.date(from: Date.new(2026, 1, 1), to: Date.new(2025, 1, 1)) }}"
puts "err_time_order=#{arg_err { fake.time(from: Time.utc(2026, 1, 1), to: Time.utc(2025, 1, 1)) }}"
puts "err_unique_block=#{arg_err { fake.unique(:k) }}"
puts "err_hex_neg=#{arg_err { fake.hex(-1) }}"
puts "err_slug_zero=#{arg_err { fake.slug(words: 0) }}"
puts "err_int_beginless=#{arg_err { fake.integer(..5) }}"
puts "err_int_wide=#{arg_err { fake.integer(-9_000_000_000_000_000_000..9_000_000_000_000_000_000) }}"
puts "err_float_endless=#{arg_err { fake.float(1.0..) }}"

# Seeds: each bit counts, and neighbours have nothing in common
puts "seed_high_bits=#{SpinFake.new(seed: 1).uuid == SpinFake.new(seed: 4_294_967_297).uuid}"
puts "seed_negative=#{SpinFake.new(seed: -1).uuid == SpinFake.new(seed: 4_294_967_295).uuid}"
firsts = (0...4096).map { |seed| SpinFake::Rng.new(seed).next_u32 }
ones = (0...32).map { |bit| firsts.count { |value| (value >> bit) & 1 == 1 } }
puts "seed_bits_even=#{ones.min > 1850 && ones.max < 2250}"

# Large ranges are even: about a third falls in the first third
third = 1_152_921_504_606_846_976
low = 3000.times.count { fake.integer(0...(3 * third)) < third }
puts "large_even=#{low.between?(880, 1120)} float=#{fake.float(0.0..1_000_000.0)}"

# What a generator returns may be changed, and leaves the wordlists alone
changed = SpinFake.new(seed: 5).first_name
kept = changed.dup
changed << "!"
puts "own_strings=#{SpinFake.new(seed: 5).first_name == kept}"
