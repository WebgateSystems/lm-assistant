# frozen_string_literal: true

require 'swagger_helper'

RSpec.describe 'Sessions', type: :request do
  describe 'Sessions' do
    path '/api/v1/session' do
      post 'Creates a session' do
        tags 'Session'
        produces 'application/json'
        consumes 'application/json'
        parameter name: :params, in: :body, schema: {
          properties: {
            user: { type: :object,
                    properties: {
                      email: { type: :string },
                      password: { type: :string }
                    } }
          },
          required: %i[email password]
        }

        response '201', 'session create' do
          let!(:user) { create(:user) }
          let(:params) do
            {
              user: {
                email: user.email,
                password: user.password
              }
            }
          end

          run_test! do
            expect(response).to match_json_schema('session/create')
          end
        end

        response '422', 'unprocessabled entity' do
          let!(:user) { create(:user) }
          let(:params) do
            {
              user: {
                email: 'test',
                password: 'test'
              }
            }
          end

          run_test! do
            expect(response).to match_json_schema('session/unprocessabled_entity')
          end
        end
      end
    end
  end
end
