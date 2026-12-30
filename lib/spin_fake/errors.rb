# frozen_string_literal: true
# strict: true

module SpinFake
  class Error < StandardError; end

  # Raised when unique(key) cannot produce a fresh value within max_retries.
  class UniqueRetryLimitError < Error; end
end
