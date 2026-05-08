# frozen_string_literal: true

module Api
  module V1
    module Assistant
      class BaseContract < ::BaseContract
        SUPPORTED_LOCALES = %w[en pl uk ru lt de fr es].freeze

        private

        def supported_locale?(locale)
          SUPPORTED_LOCALES.include?(locale.to_s)
        end

        def canonical_locale(locale)
          locale.to_s.strip.downcase == 'ua' ? 'uk' : locale.to_s.strip.downcase
        end
      end
    end
  end
end
