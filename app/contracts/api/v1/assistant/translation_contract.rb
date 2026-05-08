# frozen_string_literal: true

module Api
  module V1
    module Assistant
      class TranslationContract < BaseContract
        params do
          required(:source_locale).filled(:string)
          required(:target_locales).array(:string)
          required(:content).hash
          optional(:content_format).maybe(:string)
          optional(:author_style).maybe(:hash)
          optional(:metadata).maybe(:hash)
          optional(:options).maybe(:hash)
        end

        rule(:source_locale) do
          key.failure('is not supported') unless supported_locale?(canonical_locale(value))
        end

        rule(:target_locales) do
          locales = value.map { |locale| canonical_locale(locale) }
          key.failure('must include at least one locale') if locales.empty?
          key.failure('contains unsupported locales') unless locales.all? { |locale| supported_locale?(locale) }
          key.failure('must not include source_locale') if locales.include?(canonical_locale(values[:source_locale]))
        end

        rule(:content) do
          key.failure('must include at least one field') if value.empty?
          key.failure('must include non-empty values') unless value.values.any? { |item| item.to_s.strip.present? }
        end
      end
    end
  end
end
