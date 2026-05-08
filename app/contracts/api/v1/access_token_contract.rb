# frozen_string_literal: true

module Api
  module V1
    class AccessTokenContract < BaseContract
      params do
        required(:active).filled(:bool)
      end
    end
  end
end
