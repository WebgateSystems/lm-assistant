# frozen_string_literal: true

module Api
  module V1
    module Assistant
      module CommentModerations
        class Create < BaseTask
          REQUIRED_KEYS = %w[
            decision toxicity_score spam_score hate_score confidence reason normalized_comment
          ].freeze

          def call
            payload = validate_with(CommentModerationContract, normalized_payload)
            ai_result = ai_json_completion(
              prompt_file: 'comment_moderation_prompt.txt',
              payload: payload,
              required_keys: REQUIRED_KEYS,
              temperature: 0.0
            )

            complete_successfully(ai_result)
          rescue ::Ai::Error => e
            handle_ai_error(e)
          end

          private

          def normalized_payload
            payload = payload_for(:comment_moderation)
            payload[:locale] = canonical_locale(payload[:locale])
            payload
          end
        end
      end
    end
  end
end
