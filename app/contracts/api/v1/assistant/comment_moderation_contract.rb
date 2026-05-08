# frozen_string_literal: true

module Api
  module V1
    module Assistant
      class CommentModerationContract < BaseContract
        params do
          required(:locale).filled(:string)
          required(:comment).hash do
            required(:content).filled(:string)
            optional(:author_name).maybe(:string)
            optional(:author_email).maybe(:string)
            optional(:ip_address).maybe(:string)
            optional(:user_agent).maybe(:string)
          end
          optional(:commentable).maybe(:hash)
          optional(:context).maybe(:hash)
          optional(:metadata).maybe(:hash)
        end

        rule(:locale) do
          key.failure('is not supported') unless supported_locale?(canonical_locale(value))
        end
      end
    end
  end
end
