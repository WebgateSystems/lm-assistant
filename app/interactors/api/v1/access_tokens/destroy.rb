module Api
  module V1
    module AccessTokens
      class Destroy < BaseInteractor
        def call
          return not_found unless access_token
          return access_denied unless user_have_access?

          access_token.destroy
        end

        private

        def user_have_access?
          access_token.user_id == current_user.id
        end

        def access_token
          @access_token ||= ::AccessToken.find_by(id: params[:id])
        end
      end
    end
  end
end
