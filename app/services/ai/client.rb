# frozen_string_literal: true

require_relative 'error'
require 'openai'

module Ai
  class Client
    attr_reader :model

    TEMPERATURE_UNSUPPORTED_MODEL = /\A(?:gpt-5|o\d)/i

    def initialize(model: nil, temperature: nil, api_key: nil)
      @model = model.presence || setting(:ai_model, default: 'gpt-5.2')
      @temperature = temperature.nil? ? setting(:ai_temperature, default: 0.2).to_f : temperature
      @client = OpenAI::Client.new(api_key: api_key.presence || setting(:chat_gpt_api_key, default: nil))
    end

    def self.supports_temperature?(model)
      !model.to_s.match?(TEMPERATURE_UNSUPPORTED_MODEL)
    end

    def call(messages:)
      response = @client.chat.completions.create(completion_payload(messages))

      response.choices.first.message.content
    rescue StandardError => e
      Rails.logger.error("[AI PROVIDER ERROR] #{e.class}: #{e.message}")
      raise ProviderError, 'AI provider request failed'
    end

    private

    def completion_payload(messages)
      payload = { model: model, messages: messages }
      payload[:temperature] = @temperature if self.class.supports_temperature?(model)
      payload
    end

    def setting(key, default:)
      return default unless defined?(Settings)
      return default unless Settings.respond_to?(key)

      value = Settings.public_send(key)
      value.presence || default
    end
  end
end
