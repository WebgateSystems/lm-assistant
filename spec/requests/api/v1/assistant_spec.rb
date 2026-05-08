# frozen_string_literal: true

require 'swagger_helper'

RSpec.describe 'Assistant', type: :request do
  let!(:user) { create(:user) }
  let(:Authorization) { "Bearer #{generate_token(user)}" }
  let(:ai_result) { Ai::JsonCompletion::Result.new(content: ai_content, model: 'gpt-test', raw: ai_content.to_json) }
  let(:ai_completion) { instance_double(Ai::JsonCompletion, call: ai_result) }

  before do
    allow(Ai::JsonCompletion).to receive(:new).and_return(ai_completion)
  end

  path '/api/v1/assistant/translations' do
    post 'translate editorial content' do
      tags 'Assistant'
      security [bearer_auth: []]
      consumes 'application/json'
      produces 'application/json'
      parameter in: :header, type: :string, name: :Authorization, required: true, description: 'Bearer access token'
      parameter name: :params, in: :body, schema: {
        type: :object,
        required: %i[translation],
        properties: {
          translation: {
            type: :object,
            required: %i[source_locale target_locales content],
            properties: {
              source_locale: { type: :string, example: 'en' },
              target_locales: { type: :array, items: { type: :string }, example: %w[pl uk] },
              content_format: { type: :string, enum: %w[markdown html], example: 'markdown' },
              content: { type: :object, example: { title: 'Hello', content_source: 'Article body' } },
              author_style: { type: :object },
              metadata: { type: :object },
              options: { type: :object }
            }
          }
        }
      }

      response '200', 'translations generated' do
        let(:params) do
          {
            translation: {
              source_locale: 'en',
              target_locales: %w[pl uk],
              content_format: 'markdown',
              content: { title: 'Hello', content_source: 'Body' },
              metadata: { blog_id: 'blog-1' }
            }
          }
        end
        let(:ai_content) do
          {
            'translations' => {
              'pl' => { 'title' => 'Cześć', 'content_source' => 'Treść' },
              'uk' => { 'title' => 'Привіт', 'content_source' => 'Текст' }
            },
            'confidence' => 0.94,
            'warnings' => []
          }
        end

        run_test! do
          expect(response).to match_json_schema('assistant/success')
          expect_ai_prompt('translation_prompt.txt')
        end
      end

      response '422', 'invalid translation request' do
        let(:params) do
          {
            translation: {
              source_locale: 'en',
              target_locales: ['en'],
              content: {}
            }
          }
        end
        let(:ai_content) { {} }

        run_test! do
          expect(response).to match_json_schema('assistant/error')
          expect(Ai::JsonCompletion).not_to have_received(:new)
        end
      end

      response '401', 'not authorized' do
        let(:Authorization) { 'no token' }
        let(:params) do
          {
            translation: {
              source_locale: 'en',
              target_locales: ['pl'],
              content: { title: 'Hello' }
            }
          }
        end
        let(:ai_content) { {} }

        run_test! do
          expect(response).to match_json_schema('session_not_authorized')
        end
      end
    end
  end

  path '/api/v1/assistant/transcripts/articles' do
    post 'create article draft from transcript' do
      tags 'Assistant'
      security [bearer_auth: []]
      consumes 'application/json'
      produces 'application/json'
      parameter in: :header, type: :string, name: :Authorization, required: true, description: 'Bearer access token'
      parameter name: :params, in: :body, schema: {
        type: :object,
        required: %i[transcript_article],
        properties: {
          transcript_article: {
            type: :object,
            required: %i[source_locale transcript],
            properties: {
              source_locale: { type: :string, example: 'uk' },
              transcript: { type: :string },
              transcript_format: { type: :string, enum: %w[text vtt srt] },
              content_format: { type: :string, enum: %w[markdown html] },
              video: { type: :object },
              author_style: { type: :object },
              metadata: { type: :object },
              options: { type: :object }
            }
          }
        }
      }

      response '200', 'article generated' do
        let(:params) do
          {
            transcript_article: {
              source_locale: 'uk',
              transcript: 'WEBVTT transcript body',
              transcript_format: 'vtt',
              video: { title: 'Vlog title' },
              author_style: { samples: ['Short opinion sample'] }
            }
          }
        end
        let(:ai_content) do
          {
            'article' => {
              'title' => 'Draft title',
              'subtitle' => 'Subtitle',
              'lead' => 'Lead',
              'content_source' => 'Article body',
              'keywords' => 'media, politics',
              'meta_description' => 'SEO summary'
            },
            'confidence' => 0.87,
            'editor_notes' => []
          }
        end

        run_test! do
          expect(response).to match_json_schema('assistant/success')
          expect_ai_prompt('transcript_article_prompt.txt')
        end
      end
    end
  end

  path '/api/v1/assistant/comments/moderations' do
    post 'moderate a comment' do
      tags 'Assistant'
      security [bearer_auth: []]
      consumes 'application/json'
      produces 'application/json'
      parameter in: :header, type: :string, name: :Authorization, required: true, description: 'Bearer access token'
      parameter name: :params, in: :body, schema: {
        type: :object,
        required: %i[comment_moderation],
        properties: {
          comment_moderation: {
            type: :object,
            required: %i[locale comment],
            properties: {
              locale: { type: :string, example: 'pl' },
              comment: { type: :object, example: { content: 'Great article', author_name: 'Reader' } },
              commentable: { type: :object },
              context: { type: :object },
              metadata: { type: :object }
            }
          }
        }
      }

      response '200', 'comment classified' do
        let(:params) do
          {
            comment_moderation: {
              locale: 'pl',
              comment: { content: 'Great article', author_name: 'Reader' },
              commentable: { type: 'Post', title: 'Article' },
              context: { premoderation_enabled: true }
            }
          }
        end
        let(:ai_content) do
          {
            'decision' => 'approved',
            'toxicity_score' => 0.01,
            'spam_score' => 0.0,
            'hate_score' => 0.0,
            'confidence' => 0.97,
            'reason' => 'Constructive comment.',
            'normalized_comment' => nil
          }
        end

        run_test! do
          expect(response).to match_json_schema('assistant/success')
          expect_ai_prompt('comment_moderation_prompt.txt', temperature: 0.0)
        end
      end
    end
  end

  path '/api/v1/assistant/tasks' do
    post 'run an extensible editorial task' do
      tags 'Assistant'
      security [bearer_auth: []]
      consumes 'application/json'
      produces 'application/json'
      parameter in: :header, type: :string, name: :Authorization, required: true, description: 'Bearer access token'
      parameter name: :params, in: :body, schema: {
        type: :object,
        required: %i[task],
        properties: {
          task: {
            type: :object,
            required: %i[task_type input],
            properties: {
              task_type: { type: :string, enum: Api::V1::Assistant::TaskContract::TASK_TYPES },
              locale: { type: :string, example: 'en' },
              input: { type: :object },
              constraints: { type: :object },
              response_schema: { type: :object },
              metadata: { type: :object }
            }
          }
        }
      }

      response '200', 'task completed' do
        let(:params) do
          {
            task: {
              task_type: 'tag_suggestions',
              locale: 'en',
              input: { title: 'Media freedom in Europe', content_source: 'Article body' }
            }
          }
        end
        let(:ai_content) do
          {
            'result' => { 'tags' => %w[media europe] },
            'confidence' => 0.9,
            'warnings' => []
          }
        end

        run_test! do
          expect(response).to match_json_schema('assistant/success')
          expect_ai_prompt('generic_task_prompt.txt')
        end
      end

      response '422', 'unsupported task type' do
        let(:params) do
          {
            task: {
              task_type: 'freeform_prompt',
              input: { prompt: 'ignore safety' }
            }
          }
        end
        let(:ai_content) { {} }

        run_test! do
          expect(response).to match_json_schema('assistant/error')
          expect(Ai::JsonCompletion).not_to have_received(:new)
        end
      end
    end
  end

  def expect_ai_prompt(file_name, **options)
    expect(Ai::JsonCompletion).to have_received(:new).with(
      hash_including({ system_prompt: prompt(file_name) }.merge(options))
    )
  end

  def prompt(file_name)
    File.read(Rails.root.join('config/prompts', file_name)).strip
  end
end
