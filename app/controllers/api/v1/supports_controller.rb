module Api
  module V1
    class SupportsController < AuthentificateController
      def reply
        result = Api::V1::Supports::Reply.call(params:, current_user:)
        return render(json: { data: result.form }, status: result.status) if result.success?

        render(json: { errors: result.message }, status: result.status)
      end
    end
  end
end
