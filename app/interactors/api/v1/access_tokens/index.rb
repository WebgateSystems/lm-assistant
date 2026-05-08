module Api
  module V1
    module AccessTokens
      class Index < BaseInteractor
        def call
          context.form = current_user.access_tokens
          context.status = :ok
        end
      end
    end
  end
end
