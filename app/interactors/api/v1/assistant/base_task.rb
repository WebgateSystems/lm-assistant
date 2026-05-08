# frozen_string_literal: true

module Api
  module V1
    module Assistant
      class BaseTask < BaseInteractor
        private

        def validate_with(contract_class, payload)
          result = contract_class.new.call(payload)
          return result.to_h if result.success?

          context.message = result.errors.to_h
          context.status = :unprocessable_entity
          context.fail!
        end

        def ai_json_completion(prompt_file:, payload:, required_keys:, temperature: nil)
          ::Ai::JsonCompletion.new(
            system_prompt: prompt(prompt_file),
            input: payload,
            required_keys: required_keys,
            temperature: temperature
          ).call
        end

        def complete_successfully(ai_result)
          context.form = ai_result.content
          context.model = ai_result.model
          context.status = :ok
        end

        def handle_ai_error(error)
          Rails.logger.error("[LM ASSISTANT ERROR] #{error.class}: #{error.message}")
          context.message = [error.message]
          context.status = :unprocessable_entity
          context.fail!
        end

        def prompt(file_name)
          File.read(Rails.root.join('config/prompts', file_name)).strip
        end

        def payload_for(required_key)
          context.params.require(required_key).to_unsafe_h.deep_symbolize_keys
        end

        def canonical_locale(locale)
          locale.to_s.strip.downcase == 'ua' ? 'uk' : locale.to_s.strip.downcase
        end
      end
    end
  end
end
