# frozen_string_literal: true

RSpec.describe Dry::Transaction::Callable do
  it "preserves the identity of a positional hash" do
    input = {count: 1}
    operation = described_class.new(->(hash) { hash[:count] += 1 })
    operation.call(input)
    expect(input[:count]).to eq(2)
  end

  it "preserves the last hash passed to a method with positional arguments" do
    receiver = Object.new
    def receiver.call(_first, last)
      last
    end
    input = {count: 1}
    expect(described_class.new(receiver).call(:first, input)).to equal(input)
  end

  it "passes hashes as keywords to operations that declare them" do
    operation = described_class.new(->(input, count:, offset: 1) { input * count + offset })
    expect(operation.call(3, {count: 2})).to eq(7)
  end

  it "supports keyword rest arguments" do
    operation = described_class.new(->(**options) { options.fetch(:count) })
    expect(operation.call({count: 2})).to eq(2)
  end
end
