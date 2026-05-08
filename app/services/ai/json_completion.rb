# frozen_string_literal: true

require_relative 'client'
require 'json'

module Ai
  class JsonCompletion
    Result = Struct.new(:content, :model, :raw, keyword_init: true)

    def initialize(system_prompt:, input:, required_keys:, model: nil, temperature: nil, client: nil)
      @system_prompt = system_prompt
      @input = input
      @required_keys = required_keys.map(&:to_s)
      @client = client || Client.new(model:, temperature:)
    end

    def call
      raw = @client.call(messages: messages)
      raise EmptyResponseError, 'AI provider returned an empty response' if raw.blank?

      content = parse_json(raw)
      validate_schema!(content)

      Result.new(content:, model: @client.model, raw:)
    end

    private

    def messages
      [
        { role: 'system', content: @system_prompt },
        { role: 'user', content: JSON.pretty_generate(@input) }
      ]
    end

    def parse_json(raw)
      JSON.parse(strip_markdown_fence(raw))
    rescue JSON::ParserError => e
      Rails.logger.error("[AI JSON ERROR] #{e.class}: #{e.message}")
      raise InvalidJsonError, 'AI provider returned invalid JSON'
    end

    def strip_markdown_fence(raw)
      raw.to_s.strip
         .sub(/\A```(?:json)?\s*/i, '')
         .sub(/\s*```\z/, '')
         .strip
    end

    def validate_schema!(content)
      raise InvalidSchemaError, 'AI response must be a JSON object' unless content.is_a?(Hash)

      missing = @required_keys - content.keys.map(&:to_s)
      return if missing.empty?

      raise InvalidSchemaError, "AI response is missing required keys: #{missing.join(', ')}"
    end
  end
end
