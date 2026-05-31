# rbs_inline: enabled
# frozen_string_literal: true

module Lrama
  module Bitmap
    # @rbs!
    #   type bitmap = Integer

    # Scan in Fixnum-sized chunks so the inner loop never allocates a Bignum.
    # A Fixnum is the machine word minus the sign bit and one tag bit.
    FIXNUM_BITS = 0.size * 8 - 2 #: Integer
    WORD_MASK = (1 << FIXNUM_BITS) - 1 #: Integer

    # @rbs (Array[Integer] ary) -> bitmap
    def self.from_array(ary)
      bit = 0

      ary.each do |int|
        bit |= (1 << int)
      end

      bit
    end

    # @rbs (Integer int) -> bitmap
    def self.from_integer(int)
      1 << int
    end

    # @rbs (bitmap int) -> Array[Integer]
    def self.to_array(int)
      a = [] #: Array[Integer]
      base = 0

      while int > 0 do
        word = int & WORD_MASK
        while word > 0
          lsb = word & -word
          a << (base + lsb.bit_length - 1)
          word ^= lsb
        end
        int >>= FIXNUM_BITS
        base += FIXNUM_BITS
      end

      a
    end

    # @rbs (bitmap int, Integer size) -> Array[bool]
    def self.to_bool_array(int, size)
      Array.new(size) { |i| int[i] == 1 }
    end
  end
end
