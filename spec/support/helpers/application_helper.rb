# frozen_string_literal: true

module ApplicationHelper
  VALID_PICTURE_PATH = 'spec/fixtures/test.png'

  def generate_token(user)
    user.access_tokens.create.token
  end

  def uploaded_image
    Rack::Test::UploadedFile.new(VALID_PICTURE_PATH)
  end
end
