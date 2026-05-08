module Api
  module V1
    module AccessTokens
      class Create < BaseInteractor
        def call
          context.form = current_user.access_tokens.create
          context.status = :created
        end
      end
    end
  end
end
