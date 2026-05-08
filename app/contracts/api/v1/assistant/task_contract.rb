# frozen_string_literal: true

module Api
  module V1
    module Assistant
      class TaskContract < BaseContract
        TASK_TYPES = %w[
          editorial_suggestions
          seo_metadata
          content_summary
          tag_suggestions
        ].freeze

        params do
          required(:task_type).filled(:string)
          required(:input).hash
          optional(:locale).maybe(:string)
          optional(:constraints).maybe(:hash)
          optional(:response_schema).maybe(:hash)
          optional(:metadata).maybe(:hash)
        end

        rule(:task_type) do
          key.failure('is not supported') unless TASK_TYPES.include?(value.to_s)
        end

        rule(:locale) do
          next if value.blank?

          key.failure('is not supported') unless supported_locale?(canonical_locale(value))
        end

        rule(:input) do
          key.failure('must include at least one field') if value.empty?
        end
      end
    end
  end
end
