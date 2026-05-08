# rubocop:disable I18n/GetText/DecorateString
require 'rails_helper'

RSpec.describe Api::V1::Supports::Reply, type: :interactor do
  let(:user) { create(:user) }
  let(:prompt_content) { File.read(Rails.root.join('config/prompts/support_reply_prompt.txt')).strip }

  let(:params) do
    ActionController::Parameters.new(
      support: {
        conversation_id: SecureRandom.uuid,
        user_id: user.id,
        message: 'How can I reset my password?',
        previous_messages: [
          { sender: 'user', text: 'Hello' },
          { sender: 'assistant', text: 'Hi! How can I help you?' }
        ],
        metadata: { topic: 'account' }
      }
    )
  end

  let(:fake_gpt_response) do
    {
      reply: 'You can reset your password via Settings → Account → Reset Password.',
      confidence: 0.98,
      handover: false
    }.to_json
  end

  let(:gpt_service_instance) { instance_double(GptService, call: fake_gpt_response) }

  before do
    allow(GptService).to receive(:new).and_return(gpt_service_instance)
  end

  describe '#call' do
    context 'when GPT service returns valid JSON' do
      let(:context) { described_class.call(params: params) }

      it 'returns success' do
        expect(context).to be_a_success
        expect(context.status).to eq(:ok)
      end

      it 'calls GptService with a prompt containing conversation history' do
        described_class.call(params: params)

        expect(GptService).to have_received(:new).with(
          prompt: a_string_including(prompt_content, 'Conversation history:', 'New user message:')
        )
      end

      it 'parses GPT response correctly' do
        expect(context.form['reply']).to eq('You can reset your password via Settings → Account → Reset Password.')
        expect(context.form['confidence']).to eq(0.98)
        expect(context.form['handover']).to be false
      end
    end

    context 'when GPT service returns invalid JSON' do
      before do
        allow(gpt_service_instance).to receive(:call).and_return('invalid json')
      end

      let(:context) { described_class.call(params: params) }

      it 'falls back to default handover response' do
        expect(context.form['handover']).to be true
        expect(context.form['confidence']).to eq(0.0)
      end
    end

    context 'when an unexpected error occurs' do
      let(:logger_spy) { instance_spy(Logger) }
      let(:context) { described_class.call(params: params) }

      before do
        allow(Rails).to receive(:logger).and_return(logger_spy)
        allow(GptService).to receive(:new).and_raise(StandardError, 'Connection failed')
      end

      it 'fails with unprocessable_entity status' do
        expect(context).to be_a_failure
        expect(context.status).to eq(:unprocessable_entity)
        expect(context.handover).to be true
      end

      it 'logs the error' do
        described_class.call(params: params)

        expect(logger_spy).to have_received(:error).with(
          a_string_including('[Assistant::ChatMessage]', 'StandardError', 'Connection failed')
        )
      end
    end
  end
end
# rubocop:enable I18n/GetText/DecorateString
