# frozen_string_literal: true

require 'rails_helper'

class FakeChat
  def completions; end
end

class FakeCompletions
  def create(_args); end
end

RSpec.describe GptService do
  subject(:service_call) { described_class.new(prompt: prompt).call }

  let(:prompt) { 'Test prompt' }
  let(:fake_response_text) { 'Mocked GPT response' }

  let(:mock_client) { instance_double(OpenAI::Client) }
  let(:mock_chat) { instance_double(FakeChat) }
  let(:mock_completions) { instance_double(FakeCompletions) }
  let(:mock_completion) do
    OpenStruct.new(
      choices: [OpenStruct.new(message: OpenStruct.new(content: fake_response_text))]
    )
  end

  before do
    allow(OpenAI::Client).to receive(:new).and_return(mock_client)
    allow(mock_client).to receive(:chat).and_return(mock_chat)
    allow(mock_chat).to receive(:completions).and_return(mock_completions)
    allow(mock_completions).to receive(:create).and_return(mock_completion)
  end

  describe '#call' do
    it 'returns response from OpenAI mock' do
      expect(service_call).to eq(fake_response_text)
    end

    it 'sends the correct payload to OpenAI' do
      service_call
      expect(mock_completions).to have_received(:create).with(expected_payload)
    end

    context 'when an error occurs' do
      let(:logger_spy) { instance_spy(Logger) }

      before do
        allow(mock_completions).to receive(:create).and_raise(StandardError, 'API failed')
        allow(Rails).to receive(:logger).and_return(logger_spy)

        described_class.new(prompt: prompt).call
      end

      it 'returns nil when an error occurs' do
        expect(described_class.new(prompt: prompt).call).to be_nil
      end

      it 'logs the error to Rails.logger' do
        expect(logger_spy).to have_received(:error).with(a_string_including(
                                                           '[GPT SERVICE ERROR]',
                                                           'StandardError',
                                                           'API failed'
                                                         ))
      end
    end
  end

  def expected_payload
    hash_including(
      model: 'gpt-5-mini',
      messages: [hash_including(role: 'user', content: prompt)]
    )
  end
end
