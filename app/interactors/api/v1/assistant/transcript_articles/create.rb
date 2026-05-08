# frozen_string_literal: true

module Api
  module V1
    module Assistant
      module TranscriptArticles
        class Create < BaseTask
          REQUIRED_KEYS = %w[article confidence editor_notes].freeze

          def call
            payload = validate_with(TranscriptArticleContract, normalized_payload)
            ai_result = ai_json_completion(
              prompt_file: 'transcript_article_prompt.txt',
              payload: payload,
              required_keys: REQUIRED_KEYS
            )

            complete_successfully(ai_result)
          rescue ::Ai::Error => e
            handle_ai_error(e)
          end

          private

          def normalized_payload
            payload = payload_for(:transcript_article)
            payload[:source_locale] = canonical_locale(payload[:source_locale])
            payload[:transcript_format] ||= 'text'
            payload[:content_format] ||= 'markdown'
            payload
          end
        end
      end
    end
  end
end
