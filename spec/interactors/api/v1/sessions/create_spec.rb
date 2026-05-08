# frozen_string_literal: true

RSpec.describe Api::V1::Sessions::Create do
  subject(:context) { described_class.call(params:, current_user: user) }

  let!(:user) { create(:user) }

  describe 'method call' do
    context 'when valid data' do
      let(:params) do
        {
          user: {
            email: user.email,
            password: 'Password1'
          }
        }
      end

      it 'is create Session' do
        expect { context }.to change(AccessToken, :count).from(0).to(1)
      end

      it 'is return 201(created) status' do
        expect(context.status).to eq(:created)
      end

      it 'returns access_token' do
        expect(context.access_token).not_to be_nil
      end

      it 'is success' do
        expect(context).to be_a_success
      end
    end
  end
end
