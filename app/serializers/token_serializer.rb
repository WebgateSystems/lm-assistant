# frozen_string_literal: true

class TokenSerializer < ApplicationSerializer
  attributes :id, :token, :active, :created_at, :updated_at
end
