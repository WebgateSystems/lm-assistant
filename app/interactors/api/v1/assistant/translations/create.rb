# frozen_string_literal: true

module Api
  module V1
    module Assistant
      module Translations
        class Create < BaseTask
          REQUIRED_KEYS = %w[translations confidence warnings].freeze

          def call
            payload = validate_with(TranslationContract, normalized_payload)
            ai_result = ai_json_completion(
              prompt_file: 'translation_prompt.txt',
              payload: payload,
              required_keys: REQUIRED_KEYS
            )

            complete_successfully(ai_result)
          rescue ::Ai::Error => e
            handle_ai_error(e)
          end

          private

          def normalized_payload
            payload = payload_for(:translation)
            payload[:source_locale] = canonical_locale(payload[:source_locale])
            payload[:target_locales] = Array(payload[:target_locales]).map { |locale| canonical_locale(locale) }
            payload
          end
        end
      end
    end
  end
end
