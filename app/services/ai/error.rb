# frozen_string_literal: true

module Ai
  class Error < StandardError; end
  class ProviderError < Error; end
  class EmptyResponseError < Error; end
  class InvalidJsonError < Error; end
  class InvalidSchemaError < Error; end
end
