# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Ai::JsonCompletion do
  subject(:completion) do
    described_class.new(
      system_prompt: 'Return JSON.',
      input: { title: 'Hello' },
      required_keys: required_keys,
      client: client
    )
  end

  let(:required_keys) { %w[result confidence] }
  let(:client) { instance_double(Ai::Client, call: raw_response, model: 'gpt-test') }
  let(:raw_response) { { result: { title: 'Cześć' }, confidence: 0.9 }.to_json }

  describe '#call' do
    it 'returns parsed JSON with model metadata' do
      result = completion.call

      expect(result.content['result']['title']).to eq('Cześć')
      expect(result.model).to eq('gpt-test')
    end

    it 'sends system prompt and JSON input to the client' do
      completion.call

      expect_client_messages
    end

    context 'when the provider wraps JSON in a markdown fence' do
      let(:raw_response) { "```json\n{\"result\":{\"title\":\"Cześć\"},\"confidence\":0.9}\n```" }

      it 'strips the fence before parsing' do
        expect(completion.call.content['confidence']).to eq(0.9)
      end
    end

    context 'when the response is blank' do
      let(:raw_response) { '' }

      it 'raises an empty response error' do
        expect { completion.call }.to raise_error(Ai::EmptyResponseError)
      end
    end

    context 'when the response is not JSON' do
      let(:raw_response) { 'not json' }

      it 'raises an invalid JSON error' do
        expect { completion.call }.to raise_error(Ai::InvalidJsonError)
      end
    end

    context 'when required keys are missing' do
      let(:raw_response) { { result: {} }.to_json }

      it 'raises an invalid schema error' do
        expect { completion.call }.to raise_error(Ai::InvalidSchemaError, /confidence/)
      end
    end
  end

  def expect_client_messages
    expect(client).to have_received(:call).with(
      messages: [
        hash_including(role: 'system', content: 'Return JSON.'),
        hash_including(role: 'user', content: a_string_including('"title": "Hello"'))
      ]
    )
  end
end
