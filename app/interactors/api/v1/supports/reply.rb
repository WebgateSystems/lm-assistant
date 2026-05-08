module Api
  module V1
    module Supports
      class Reply < BaseInteractor
        PROMPT_FILE = 'support_reply_prompt.txt'.freeze

        def call
          gpt_response = ::GptService.new(prompt: gpt_message).call

          context.form = parse_response(gpt_response)
          context.status = :ok
        rescue StandardError => e
          handle_error(e)
        end

        private

        def gpt_message
          previous = (permit_params[:previous_messages] || []).map do |msg|
            "#{msg['sender']}: #{msg['text']}"
          end.join("\n")

          <<~MESSAGE
            #{prompt}

            Conversation history:
            #{previous}

            New user message:
            "#{permit_params[:message]}"
          MESSAGE
        end

        def prompt
          File.read(Rails.root.join('config/prompts', PROMPT_FILE)).strip
        end

        def parse_response(raw)
          JSON.parse(raw)
        rescue JSON::ParserError
          {
            'reply' => "I'm transferring your request to a specialist who can help you further.",
            'confidence' => 0.0,
            'handover' => true
          }
        end

        def handle_error(error)
          Rails.logger.error("[Assistant::ChatMessage] #{error.class}: #{error.message}")
          context.reply = I18n.t('erorrs.reply.request')
          context.handover = true
          context.status = :unprocessable_entity
          context.fail!
        end

        def permit_params
          context.params.require(:support).permit(:conversation_id, :user_id, :message,
                                                  previous_messages: %i[sender text], metadata: {})
        end
      end
    end
  end
end
