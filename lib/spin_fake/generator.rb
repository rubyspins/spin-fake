# frozen_string_literal: true
# strict: true

require "date"
require "time"
require_relative "data"
require_relative "errors"
require_relative "rng"

module SpinFake
  # Explicit seedable synthetic test data generator (zero global state).
  class Generator
    DEFAULT_FROM_DATE = Date.new(2020, 1, 1)
    DEFAULT_TO_DATE = Date.new(2030, 12, 31)
    DEFAULT_FROM_TIME = Time.utc(2020, 1, 1)
    DEFAULT_TO_TIME = Time.utc(2030, 12, 31)

    def initialize(seed: nil)
      @rng = Rng.new(seed)
      @unique = {}
    end

    def seed = @rng.seed

    # Person
    def first_name = pick(Data::FIRST_NAMES)
    def last_name = pick(Data::LAST_NAMES)
    def name = "#{first_name} #{last_name}"

    def username = "#{first_name.downcase}_#{last_name.downcase}_#{@rng.next_int(100)}"

    # Internet (RFC 2606 domains & RFC 5737 IPv4 prefixes)
    def domain = pick(Data::DOMAINS)

    def email(name: nil)
      local = name.nil? ? "#{first_name.downcase}.#{last_name.downcase}" : sanitize_local(name)
      "#{local}@#{domain}"
    end

    def slug(words: 2)
      raise ArgumentError, "words must be a positive Integer" unless words.is_a?(Integer) && words > 0

      parts = []
      words.times { |i| parts << (i.even? ? pick(Data::ADJECTIVES) : pick(Data::NOUNS)) }
      parts.join("-")
    end

    def url(path: nil)
      suffix = path.nil? ? "/#{pick(Data::URL_SECTIONS)}/#{slug(words: 2)}" : normalize_path(path)
      "https://#{domain}#{suffix}"
    end

    def ipv4 = "#{pick(Data::IPV4_PREFIXES)}.#{1 + @rng.next_int(254)}"

    # Text
    def word = @rng.next_int(2) == 0 ? pick(Data::ADJECTIVES) : pick(Data::NOUNS)

    def words(count = 3)
      raise ArgumentError, "count must be a non-negative Integer" unless count.is_a?(Integer) && count >= 0

      Array.new(count) { word }
    end

    def sentence(words: 7)
      raise ArgumentError, "words must be a positive Integer" unless words.is_a?(Integer) && words > 0
      return natural_sentence if words == 7

      list = self.words(words)
      first = list[0] || ""
      list[0] = first.capitalize
      "#{list.join(" ")}."
    end

    def paragraph(sentences: 3)
      raise ArgumentError, "sentences must be a positive Integer" unless sentences.is_a?(Integer) && sentences > 0

      Array.new(sentences) { sentence }.join(" ")
    end

    # Identifiers
    def uuid
      bytes = @rng.next_bytes(16).bytes
      bytes[6] = ((bytes[6] || 0) & 0x0f) | 0x40
      bytes[8] = ((bytes[8] || 0) & 0x3f) | 0x80
      format_uuid(bytes)
    end

    def hex(length = 16)
      raise ArgumentError, "length must be a non-negative Integer" unless length.is_a?(Integer) && length >= 0

      chars_from(Data::HEX_CHARS, length)
    end

    def alphanumeric(length = 12)
      raise ArgumentError, "length must be a non-negative Integer" unless length.is_a?(Integer) && length >= 0

      chars_from(Data::ALNUM_CHARS, length)
    end

    # Numbers & collections
    def integer(range = 0..100)
      raise ArgumentError, "range must be a Range" unless range.is_a?(Range)

      raise ArgumentError, "range must have an Integer at both ends" unless range.begin.is_a?(Integer) && range.end.is_a?(Integer)

      min = range.begin.to_i # strict: allow Range endpoints are checked to be Integer
      max = range.end.to_i # strict: allow Range endpoints are checked to be Integer
      max -= 1 if range.exclude_end?
      raise ArgumentError, "range must not be empty" if max < min
      raise ArgumentError, "range must not hold more than 2**62 numbers" if too_wide?(min, max)

      min + @rng.next_int(max - min + 1)
    end

    def float(range = 0.0..1.0, decimals: nil)
      raise ArgumentError, "range must be a Range" unless range.is_a?(Range)

      raise ArgumentError, "range must have a finite number at both ends" unless finite?(range.begin) && finite?(range.end)

      min = range.begin.to_f # strict: allow Range endpoints are Numeric
      max = range.end.to_f # strict: allow Range endpoints are Numeric
      raise ArgumentError, "range must not be empty" if max < min

      value = min + (@rng.next_float * (max - min))
      decimals.nil? ? value : value.round(decimals)
    end

    def boolean = @rng.next_int(2) == 1

    def sample(array)
      raise ArgumentError, "array must be a non-empty Array" unless array.is_a?(Array) && !array.empty?

      array[@rng.next_int(array.length)]
    end

    # Dates & times
    def date(from: DEFAULT_FROM_DATE, to: DEFAULT_TO_DATE)
      raise ArgumentError, "from and to must be Date objects" unless from.is_a?(Date) && to.is_a?(Date)

      span = (to - from).to_i # strict: allow Date stdlib lacks core RBS
      raise ArgumentError, "to must be on or after from" if span < 0

      from + @rng.next_int(span + 1) # strict: allow Date stdlib lacks core RBS
    end

    def time(from: DEFAULT_FROM_TIME, to: DEFAULT_TO_TIME)
      raise ArgumentError, "from and to must be Time objects" unless from.is_a?(Time) && to.is_a?(Time)

      span = to.to_i - from.to_i
      raise ArgumentError, "to must be on or after from" if span < 0

      Time.at(from.to_i + @rng.next_int(span + 1)).utc
    end

    # Uniqueness guard
    def unique(key, max_retries: 100)
      raise ArgumentError, "unique requires a block" unless block_given?
      raise ArgumentError, "max_retries must be a positive Integer" unless max_retries.is_a?(Integer) && max_retries > 0

      seen = (@unique[key.to_sym] ||= {}) # strict: allow key is Symbol or String
      max_retries.times do
        candidate = yield
        next if seen.key?(candidate)

        seen[candidate] = true # strict: allow unique tracks arbitrary yielded values
        return candidate
      end
      raise UniqueRetryLimitError, "could not generate a unique value for #{key.inspect} in #{max_retries} attempts"
    end

    def clear_unique!(key = nil)
      if key.nil?
        @unique.clear
      else
        @unique.delete(key.to_sym) # strict: allow key is Symbol or String
      end
      nil
    end

    private

    # A copy, so that a test may change what it got.
    def pick(list) = (list[@rng.next_int(list.length)] || "").dup

    # Without a subtraction that could leave 64 bits.
    def too_wide?(min, max) = min < 0 && max >= 0 ? max >= Rng::MAX_BOUND + min : max - min >= Rng::MAX_BOUND

    def finite?(value) = value.is_a?(Integer) || (value.is_a?(Float) && value.finite?)

    def natural_sentence
      "#{pick(Data::ADJECTIVES).capitalize} #{pick(Data::NOUNS)} #{pick(Data::VERBS)} " \
        "#{pick(Data::PREPOSITIONS)} the #{pick(Data::ADJECTIVES)} #{pick(Data::NOUNS)}."
    end

    def sanitize_local(text)
      out = +""
      dot = false
      text.to_s.downcase.each_byte do |byte| # strict: allow accepts String
        if safe_local_byte?(byte)
          out << "." if dot && !out.empty?
          dot = false
          out << byte
        else
          dot = true
        end
      end
      raise ArgumentError, "name must contain at least one ASCII letter or digit" if out.empty?

      out
    end

    def safe_local_byte?(byte) = (byte >= 97 && byte <= 122) || (byte >= 48 && byte <= 57) || byte == 95 || byte == 45

    def normalize_path(path)
      str = path.to_s # strict: allow accepts String
      str.start_with?("/") ? str : "/#{str}"
    end

    def chars_from(alphabet, length)
      out = +""
      size = alphabet.bytesize
      length.times { out << (alphabet.getbyte(@rng.next_int(size)) || 0) }
      out
    end

    def format_uuid(bytes)
      hex = Data::HEX_CHARS
      out = +""
      bytes.each_with_index do |byte, idx|
        out << "-" if idx == 4 || idx == 6 || idx == 8 || idx == 10
        out << (hex.getbyte((byte >> 4) & 0x0f) || 0)
        out << (hex.getbyte(byte & 0x0f) || 0)
      end
      out
    end
  end
end
