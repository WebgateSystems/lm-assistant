class User < ApplicationRecord
  before_validation :set_id, on: :create

  has_secure_password

  has_many :access_tokens, dependent: :destroy
  validates :email, uniqueness: { case_sensitive: false }

  private

  def set_id
    self.id ||= SecureRandom.uuid
  end
end
