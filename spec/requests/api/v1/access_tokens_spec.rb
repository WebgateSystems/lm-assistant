# frozen_string_literal: true

require 'swagger_helper'

RSpec.describe 'AccessTokens', type: :request do
  describe 'AccessTokens' do
    let!(:user) { create(:user) }
    let(:Authorization) { "Bearer #{generate_token(user)}" }

    path '/api/v1/access_tokens' do
      get 'index access tokens' do
        tags 'AccessToken'
        produces 'application/json'
        consumes 'application/json'

        parameter({
                    in: :header,
                    type: :string,
                    name: :Authorization,
                    required: true,
                    description: 'Client token'
                  })

        response '200', 'index priority' do
          run_test! do
            expect(response).to match_json_schema('access_token/index')
          end
        end

        response '401', 'not aurhorized' do
          let(:Authorization) { 'no token' }

          run_test! do
            expect(response).to match_json_schema('session_not_authorized')
          end
        end
      end

      post 'Create access token' do
        tags 'AccessToken'
        produces 'application/json'
        consumes 'application/json'

        parameter({
                    in: :header,
                    type: :string,
                    name: :Authorization,
                    required: true,
                    description: 'Client token'
                  })

        response '201', 'access token created' do
          run_test! do
            expect(response).to match_json_schema('access_token/create')
          end
        end

        response '401', 'not aurhorized' do
          let(:Authorization) { 'no token' }

          run_test! do
            expect(response).to match_json_schema('session_not_authorized')
          end
        end
      end
    end

    path '/api/v1/access_tokens/{id}' do
      parameter({
                  in: :header,
                  type: :string,
                  name: :Authorization,
                  required: true,
                  description: 'Client token'
                })

      delete 'delete access_token' do
        tags 'AccessToken'
        consumes 'application/json'
        produces 'application/json'
        parameter name: :id, in: :path, type: :string

        response '204', 'delete access token' do
          let!(:access_token) { create(:access_token, user:) }
          let(:id) { access_token.id }

          run_test!
        end

        response '401', 'un authorized' do
          let(:Authorization) { 'no token' }
          let(:id) { 0 }

          run_test! do
            expect(response).to match_json_schema('session_not_authorized')
          end
        end

        response '403', 'forbidden' do
          let(:id) { create(:access_token).id }

          run_test! do
            expect(response).to match_json_schema('user_forbidden')
          end
        end

        response '404', 'not found' do
          let(:id) { 0 }

          run_test! do
            expect(response).to match_json_schema('not_found')
          end
        end
      end

      put 'update access token' do
        tags 'AccessToken'
        consumes 'application/json'
        produces 'application/json'
        parameter name: :id, in: :path, type: :string

        parameter name: :params, in: :body, schema: {
          properties: {
            access_token: { type: :object,
                            properties: {
                              aactive: { type: :boolean }
                            } }
          },
          required: %i[active]
        }

        response '200', 'update access token' do
          let!(:access_token) { create(:access_token, user:) }
          let(:params) { { active: false } }
          let(:id) { access_token.id }

          run_test! do
            expect(response).to match_json_schema('access_token/create')
          end
        end

        response '403', 'forbidden' do
          let(:params) { 'test params' }
          let(:id) { create(:access_token).id }

          run_test! do
            expect(response).to match_json_schema('user_forbidden')
          end
        end

        response '401', 'un authorized' do
          let(:Authorization) { 'no token' }
          let(:params) { 'test' }
          let(:id) { 0 }

          run_test! do
            expect(response).to match_json_schema('session_not_authorized')
          end
        end

        response '422', 'unprocessed entity' do
          let!(:access_token) { create(:access_token, user:) }
          let(:params) { { active: 'not boolean' } }
          let(:id) { access_token.id }

          run_test! do
            expect(response).to match_json_schema('access_token/unprocessed_entry')
          end
        end

        response '404', 'not found' do
          let(:params) { 'test' }
          let(:id) { 0 }

          run_test! do
            expect(response).to match_json_schema('not_found')
          end
        end
      end
    end
  end
end
