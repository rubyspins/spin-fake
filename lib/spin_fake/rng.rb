# frozen_string_literal: true
# strict: true

module SpinFake
  # Deterministic Xoshiro128++ PRNG using 32-bit unsigned arithmetic for identical output
  # across CRuby and Spinel without 64-bit signed integer overflow.
  class Rng
    MASK32 = 0xffffffff
    RANGE32 = 0x1_0000_0000
    MAX_BOUND = 0x4000_0000_0000_0000 # 2**62: what two outputs hold without leaving Spinel's 64-bit Integer
    FLOAT_STEP = 1.0 / 9_007_199_254_740_992 # 2**53

    attr_reader :seed

    def initialize(seed = nil)
      raw = seed.nil? ? Random.rand(0x7fffffff) : seed
      raise ArgumentError, "seed must be an Integer" unless raw.is_a?(Integer)

      @seed = raw
      state = seed_state(raw)
      @s0 = state[0] || 1
      @s1 = state[1] || 2
      @s2 = state[2] || 3
      @s3 = state[3] || 4
    end

    def next_u32
      result = (rotl32((@s0 + @s3) & MASK32, 7) + @s0) & MASK32
      t = (@s1 << 9) & MASK32
      @s2 ^= @s0
      @s3 ^= @s1
      @s1 ^= @s2
      @s0 ^= @s3
      @s2 ^= t
      @s3 = rotl32(@s3, 11)
      result
    end

    def next_int(bound)
      raise ArgumentError, "bound must be a positive Integer" unless bound.is_a?(Integer) && bound > 0
      raise ArgumentError, "bound must not be over 2**62" if bound > MAX_BOUND
      return 0 if bound == 1
      return next_large_int(bound) if bound > RANGE32

      limit = (RANGE32 / bound) * bound
      loop do
        val = next_u32
        return val % bound if val < limit
      end
    end

    # From 0.0 up to, not including, 1.0, with all 53 bits of a Float.
    def next_float = (((next_u32 >> 5) << 26) | (next_u32 >> 6)) * FLOAT_STEP

    def next_bytes(count)
      raise ArgumentError, "count must be a non-negative Integer" unless count.is_a?(Integer) && count >= 0

      bytes = []
      append_word_bytes(bytes, next_u32, count) while bytes.length < count
      bytes.pack("C*")
    end

    private

    def next_large_int(bound)
      limit = (MAX_BOUND / bound) * bound
      loop do
        wide = ((next_u32 & 0x7fffffff) << 31) | (next_u32 & 0x7fffffff)
        return wide % bound if wide < limit
      end
    end

    def append_word_bytes(bytes, word, count)
      shift = 0
      while shift < 32 && bytes.length < count
        bytes << ((word >> shift) & 0xff)
        shift += 8
      end
      nil
    end

    def rotl32(value, shift) = ((value << shift) | (value >> (32 - shift))) & MASK32

    def seed_state(raw)
      x = (mix32(raw & MASK32) + ((raw >> 32) & MASK32)) & MASK32 # both halves count
      state = []
      4.times do
        x = (x + 0x9e3779b9) & MASK32
        state << mix32(x)
      end
      state[0] = 1 if state[0] == 0 && state[1] == 0 && state[2] == 0 && state[3] == 0
      state
    end

    # The mixing of SplitMix32, so that seeds next to each other have nothing in common.
    def mix32(value)
      z = mul32(value ^ (value >> 16), 0x21f0aaad)
      z = mul32(z ^ (z >> 15), 0x735a2d97)
      z ^ (z >> 15)
    end

    # The low 32 bits of a product, in halves so that it never leaves 64 bits.
    def mul32(left, right) = (((left & 0xffff) * right) + ((((left >> 16) * right) & 0xffff) << 16)) & MASK32
  end
end
