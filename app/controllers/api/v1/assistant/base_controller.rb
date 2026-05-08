# frozen_string_literal: true

module Api
  module V1
    module Assistant
      class BaseController < AuthentificateController
        private

        def render_assistant_result(result)
          return render(json: success_payload(result), status: result.status) if result.success?

          render(json: { errors: result.message }, status: result.status || :unprocessable_entity)
        end

        def success_payload(result)
          {
            data: result.form,
            meta: {
              model: result.model
            }.compact
          }
        end
      end
    end
  end
end
