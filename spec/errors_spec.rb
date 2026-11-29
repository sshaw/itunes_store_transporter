require "spec_helper"

describe ITunes::Store::Transporter::TransporterMessage do
  subject { ITunes::Store::Transporter::TransporterMessage.new("some message", 1) }

  it "has the expected code and message" do
    expect(subject.code).to eq 1
    expect(subject.message).to eq "some message"
  end

  describe "#to_s" do
    it "includes the code and message" do
      expect(subject.to_s).to eq "some message (1)"
    end
  end

  describe "error predicate methods" do
    method_codes = {
      :bad_data? => [3000, 3999],
      :invalid_data? => [4000, 4999],
      :missing_data? => [5000, 5999],
      :unsupported_feature? => [6000, 6999],
      :schema_error? => [8000, 8999],
      :asset_error? => [9000, 9999]
    }

    method_codes.each do |method, codes|
      [codes.first, codes.last].each do |code|

        context "code #{code}" do
          subject { described_class.new("", code) }

          it "returns true for #{method} and #validation_error?" do
            expect(subject.public_send(method)).to be true
            expect(subject.validation_error?).to be true
          end

          (method_codes.keys - [method]).each do |other|
            it "returns false for #{other}" do
              expect(subject.public_send(other)).to be false
            end
          end
        end
      end
    end
  end
end

describe ITunes::Store::Transporter::ExecutionError do
  subject { described_class.new(messages, 1) }
  let(:messages) { 2.times.inject([]) { |err, i| err << ITunes::Store::Transporter::TransporterMessage.new("message #{i}", i) } }

  it "has the expected exitstatus and errors" do
    expect(subject.exitstatus).to eq 1
    expect(subject.errors).to eq messages
  end

  describe "#to_s" do
    it "includes each messages and its code" do
      expect(subject.to_s).to eq "message 0 (0), message 1 (1)"
    end
  end
end
