# frozen_string_literal: true

module Api
  module V1
    module Assistant
      class CommentModerationsController < BaseController
        def create
          result = CommentModerations::Create.call(params:, current_user:)
          render_assistant_result(result)
        end
      end
    end
  end
end
