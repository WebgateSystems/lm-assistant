# frozen_string_literal: true

module Api
  module V1
    module AccessTokens
      class Update < BaseInteractor
        def call
          return not_found unless access_token
          return access_denied unless user_have_access?

          current_form.success? ? good_outcome : bad_outcome
        end

        private

        def good_outcome
          access_token.update(current_form.to_h)
          context.form = access_token
          context.status = :ok
        end

        def user_have_access?
          access_token.user_id == current_user.id
        end

        def current_form
          @current_form ||= ::Api::V1::AccessTokenContract.new.call(permit_params)
        end

        def access_token
          @access_token ||= ::AccessToken.find_by(id: params[:id])
        end

        def permit_params
          params.require(:access_token).permit(:active).to_h
        end
      end
    end
  end
end
