# frozen_string_literal: true
# strict: true

require_relative "spin_fake/version"
require_relative "spin_fake/errors"
require_relative "spin_fake/rng"
require_relative "spin_fake/data"
require_relative "spin_fake/generator"

# Deterministic synthetic test data (names, emails, URLs, text, UUIDs, dates) on CRuby and Spinel.
module SpinFake
  @default = Generator.new(seed: 1)

  def self.new(seed: nil) = Generator.new(seed:)

  def self.seed!(seed)
    @default = Generator.new(seed:)
    @default.seed
  end

  def self.default = @default
  def self.first_name = @default.first_name
  def self.last_name = @default.last_name
  def self.name = @default.name
  def self.username = @default.username
  def self.domain = @default.domain
  def self.email(name: nil) = @default.email(name:)
  def self.slug(words: 2) = @default.slug(words:)
  def self.url(path: nil) = @default.url(path:)
  def self.ipv4 = @default.ipv4
  def self.word = @default.word
  def self.words(count = 3) = @default.words(count)
  def self.sentence(words: 7) = @default.sentence(words:)
  def self.paragraph(sentences: 3) = @default.paragraph(sentences:)
  def self.uuid = @default.uuid
  def self.hex(length = 16) = @default.hex(length)
  def self.alphanumeric(length = 12) = @default.alphanumeric(length)
  def self.integer(range = 0..100) = @default.integer(range)
  def self.float(range = 0.0..1.0, decimals: nil) = @default.float(range, decimals:)
  def self.boolean = @default.boolean
  def self.sample(array) = @default.sample(array)
  def self.date(from: Generator::DEFAULT_FROM_DATE, to: Generator::DEFAULT_TO_DATE) = @default.date(from:, to:)
  def self.time(from: Generator::DEFAULT_FROM_TIME, to: Generator::DEFAULT_TO_TIME) = @default.time(from:, to:)
  def self.unique(key, max_retries: 100, &) = @default.unique(key, max_retries:, &)
  def self.clear_unique!(key = nil) = @default.clear_unique!(key)
end
