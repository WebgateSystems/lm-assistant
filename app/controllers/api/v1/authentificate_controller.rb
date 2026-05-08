# frozen_string_literal: true

module Api
  module V1
    class AuthentificateController < ApplicationController
      before_action :authorize_access_request!
    end
  end
end
