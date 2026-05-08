# frozen_string_literal: true

require 'openai'

class GptService
  def initialize(prompt:, model: Settings.ai_model, temperature: Settings.ai_temperature)
    @prompt = prompt
    @model = model
    @temperature = temperature
    @client = OpenAI::Client.new(api_key: Settings.chat_gpt_api_key)
  end

  def call
    response = @client.chat.completions.create(completion_payload)

    response.choices.first.message.content
  rescue StandardError => e
    Rails.logger.error("[GPT SERVICE ERROR] #{e.class}: #{e.message}")
    nil
  end

  private

  def completion_payload
    payload = { model: @model, messages: build_messages }
    payload[:temperature] = @temperature if Ai::Client.supports_temperature?(@model)
    payload
  end

  def build_messages
    [{
      role: 'user',
      content: @prompt
    }]
  end
end
