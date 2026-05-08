# frozen_string_literal: true

require 'rails_helper'

class FakeAiChat
  def completions; end
end

class FakeAiCompletions
  def create(_args); end
end

RSpec.describe Ai::Client do
  subject(:client_call) { described_class.new(model: 'gpt-test', temperature: 0.4).call(messages: messages) }

  let(:messages) { [{ role: 'user', content: 'Hello' }] }
  let(:openai_client) { instance_double(OpenAI::Client) }
  let(:chat) { instance_double(FakeAiChat) }
  let(:completions) { instance_double(FakeAiCompletions) }
  let(:completion_response) do
    OpenStruct.new(
      choices: [OpenStruct.new(message: OpenStruct.new(content: 'AI response'))]
    )
  end

  before do
    allow(OpenAI::Client).to receive(:new).and_return(openai_client)
    allow(openai_client).to receive(:chat).and_return(chat)
    allow(chat).to receive(:completions).and_return(completions)
    allow(completions).to receive(:create).and_return(completion_response)
  end

  describe '#call' do
    it 'returns the provider response text' do
      expect(client_call).to eq('AI response')
    end

    it 'sends the configured model, messages, and temperature' do
      client_call

      expect_completion_request(model: 'gpt-test', messages: messages, temperature: 0.4)
    end

    context 'when the configured model does not support temperature' do
      subject(:client_call) { described_class.new(model: 'gpt-5.2', temperature: 0.4).call(messages: messages) }

      it 'omits temperature from the provider request' do
        client_call

        expect_completion_request(model: 'gpt-5.2', messages: messages)
      end
    end

    context 'when provider call fails' do
      let(:logger_spy) { instance_spy(Logger) }

      before do
        allow(Rails).to receive(:logger).and_return(logger_spy)
        allow(completions).to receive(:create).and_raise(StandardError, 'provider failed')
      end

      it 'raises provider error and logs the failure' do
        expect { client_call }.to raise_error(Ai::ProviderError, 'AI provider request failed')
        expect(logger_spy).to have_received(:error).with(a_string_including('[AI PROVIDER ERROR]', 'provider failed'))
      end
    end
  end

  def expect_completion_request(payload)
    expect(completions).to have_received(:create).with(payload)
  end
end
