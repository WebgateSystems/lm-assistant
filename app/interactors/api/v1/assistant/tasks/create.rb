# frozen_string_literal: true

module Api
  module V1
    module Assistant
      module Tasks
        class Create < BaseTask
          DEFAULT_REQUIRED_KEYS = %w[result confidence warnings].freeze

          def call
            payload = validate_with(TaskContract, normalized_payload)
            ai_result = ai_json_completion(
              prompt_file: 'generic_task_prompt.txt',
              payload: payload,
              required_keys: required_keys_for(payload)
            )

            complete_successfully(ai_result)
          rescue ::Ai::Error => e
            handle_ai_error(e)
          end

          private

          def normalized_payload
            payload = payload_for(:task)
            payload[:locale] = canonical_locale(payload[:locale]) if payload[:locale].present?
            payload
          end

          def required_keys_for(payload)
            payload[:response_schema].present? ? [] : DEFAULT_REQUIRED_KEYS
          end
        end
      end
    end
  end
end
