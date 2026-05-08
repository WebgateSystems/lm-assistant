# frozen_string_literal: true

module Api
  module V1
    module Assistant
      class TranscriptArticlesController < BaseController
        def create
          result = TranscriptArticles::Create.call(params:, current_user:)
          render_assistant_result(result)
        end
      end
    end
  end
end
