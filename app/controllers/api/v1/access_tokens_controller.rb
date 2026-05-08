module Api
  module V1
    class AccessTokensController < AuthentificateController
      def index
        result = Api::V1::AccessTokens::Index.call(params:, current_user:, serializer: TokenSerializer)
        default_handler(result)
      end

      def create
        result = Api::V1::AccessTokens::Create.call(params:, current_user:, serializer: TokenSerializer)
        default_handler(result)
      end

      def update
        result = Api::V1::AccessTokens::Update.call(params:, current_user:, serializer: TokenSerializer)
        default_handler(result)
      end

      def destroy
        result = Api::V1::AccessTokens::Destroy.call(params:, current_user:)
        default_handler(result)
      end
    end
  end
end
