# frozen_string_literal: true

RSpec.describe Lrama::Bitmap do
  describe ".from_array" do
    it "converts array of integer into bitmap integer" do
      expect(Lrama::Bitmap.from_array([])).to eq(0b0)
      expect(Lrama::Bitmap.from_array([0])).to eq(0b1)
      expect(Lrama::Bitmap.from_array([1])).to eq(0b10)
      expect(Lrama::Bitmap.from_array([2, 3])).to eq(0b1100)
      expect(Lrama::Bitmap.from_array([6, 4])).to eq(0b1010000)
    end
  end

  describe ".from_integer" do
    it "converts integer into bitmap integer" do
      expect(Lrama::Bitmap.from_integer(0)).to eq(0b1)
      expect(Lrama::Bitmap.from_integer(1)).to eq(0b10)
      expect(Lrama::Bitmap.from_integer(2)).to eq(0b100)
      expect(Lrama::Bitmap.from_integer(3)).to eq(0b1000)
      expect(Lrama::Bitmap.from_integer(4)).to eq(0b10000)
      expect(Lrama::Bitmap.from_integer(5)).to eq(0b100000)
      expect(Lrama::Bitmap.from_integer(6)).to eq(0b1000000)
    end
  end

  describe ".to_array" do
    it "converts non-negative bitmap integer into array of integer" do
      expect(Lrama::Bitmap.to_array(0b0)).to eq([])
      expect(Lrama::Bitmap.to_array(0b1)).to eq([0])
      expect(Lrama::Bitmap.to_array(0b10)).to eq([1])
      expect(Lrama::Bitmap.to_array(0b1100)).to eq([2, 3])
      expect(Lrama::Bitmap.to_array(0b1010000)).to eq([4, 6])
    end

    it "converts bitmaps around word boundaries" do
      expect(Lrama::Bitmap.to_array(1 << 61)).to eq([61])
      expect(Lrama::Bitmap.to_array(1 << 62)).to eq([62])
      expect(Lrama::Bitmap.to_array(1 << 63)).to eq([63])
      expect(Lrama::Bitmap.to_array(1 << 124)).to eq([124])
      expect(Lrama::Bitmap.to_array(1 << 125)).to eq([125])
    end

    it "converts dense and sparse bitmaps spanning multiple words" do
      expect(Lrama::Bitmap.to_array((1 << 130) - 1)).to eq((0...130).to_a)
      expect(Lrama::Bitmap.to_array((1 << 61) | (1 << 62) | (1 << 125))).to eq([61, 62, 125])
    end

    it "matches a simple reference implementation for random non-negative integers" do
      reference_to_array = lambda do |int|
        ary = []

        (0...int.bit_length).each do |i|
          ary << i if int[i] == 1
        end

        ary
      end

      rng = Random.new(42)

      500.times do
        int = rng.rand(1 << rng.rand(0..256))

        expect(Lrama::Bitmap.to_array(int)).to eq(reference_to_array.call(int))
      end
    end
  end

  describe '.to_bool_array' do
    it 'converts bitmap integer into array of boolean' do
      expect(Lrama::Bitmap.to_bool_array(0b0, 1)).to eq([false])
      expect(Lrama::Bitmap.to_bool_array(0b1, 1)).to eq([true])
      expect(Lrama::Bitmap.to_bool_array(0b1, 2)).to eq([true, false])
      expect(Lrama::Bitmap.to_bool_array(0b10, 2)).to eq([false, true])
      expect(Lrama::Bitmap.to_bool_array(0b1100, 4)).to eq([false, false, true, true])
      expect(Lrama::Bitmap.to_bool_array(0b1100, 7)).to eq([false, false, true, true, false, false, false])
      expect(Lrama::Bitmap.to_bool_array(0b1010000, 7)).to eq([false, false, false, false, true, false, true])
    end
  end
end
