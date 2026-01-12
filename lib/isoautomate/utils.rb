require 'redis'

module Isoautomate
  module Utils
    def self.redis_retry(max_attempts: 3, backoff_factor: 0.2)
      attempt = 0
      begin
        # Yield control to the block of code being wrapped
        yield
      rescue Redis::BaseConnectionError, Redis::TimeoutError => e
        attempt += 1
        if attempt > max_attempts
          # You can add logging here if needed
          raise e
        end
        
        sleep_time = backoff_factor * (2**(attempt - 1))
        sleep(sleep_time)
        retry
      end
    end
  end
end