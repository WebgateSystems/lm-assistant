# frozen_string_literal: true

module Api
  module V1
    module Assistant
      class TranscriptArticleContract < BaseContract
        params do
          required(:source_locale).filled(:string)
          required(:transcript).filled(:string)
          optional(:transcript_format).maybe(:string)
          optional(:content_format).maybe(:string)
          optional(:video).maybe(:hash)
          optional(:author_style).maybe(:hash)
          optional(:metadata).maybe(:hash)
          optional(:options).maybe(:hash)
        end

        rule(:source_locale) do
          key.failure('is not supported') unless supported_locale?(canonical_locale(value))
        end

        rule(:transcript_format) do
          next if value.blank?

          key.failure('must be one of text, vtt, srt') unless %w[text vtt srt].include?(value.to_s)
        end

        rule(:content_format) do
          next if value.blank?

          key.failure('must be one of markdown, html') unless %w[markdown html].include?(value.to_s)
        end
      end
    end
  end
end
