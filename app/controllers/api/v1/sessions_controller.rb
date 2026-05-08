module Api
  module V1
    class SessionsController < ApplicationController
      before_action :authorize_access_request!, except: %i[create]

      def create
        result = Api::V1::Sessions::Create.call(params:, serializer: UserSerializer)
        default_handler(result)
      end
    end
  end
end
