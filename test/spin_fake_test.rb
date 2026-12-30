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

# Module-level seeded facade
SpinFake.seed!(42)
puts "mod_email=#{SpinFake.email}"
puts "mod_uuid=#{SpinFake.uuid}"
SpinFake.seed!(42)
puts "mod_replay=#{SpinFake.email}"
