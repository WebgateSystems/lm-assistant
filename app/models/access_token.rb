class AccessToken < ApplicationRecord
  before_validation :set_id, on: :create
  before_create :generate_token

  belongs_to :user

  private

  def generate_token
    self.token = SecureRandom.hex(32)
  end

  def set_id
    self.id ||= SecureRandom.uuid
  end
end
