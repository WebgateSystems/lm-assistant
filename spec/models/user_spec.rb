# frozen_string_literal: true

RSpec.describe User, type: :model do
  describe 'columns' do
    it { is_expected.to have_db_column(:name) }
    it { is_expected.to have_db_column(:email).with_options(null: false) }
  end
end
