require 'dotenv/load'

module IsoAutomate
  module Config
    REDIS_PREFIX = "ISOAUTOMATE:"
    WORKERS_SET  = "#{REDIS_PREFIX}workers"
    
    # Folders
    SCREENSHOT_FOLDER = "screenshots"
    ASSERTION_FOLDER  = File.join(SCREENSHOT_FOLDER, "failures")

    # Redis Defaults
    DEFAULT_HOST = ENV['REDIS_HOST'] || 'localhost'
    DEFAULT_PORT = (ENV['REDIS_PORT'] || 6379).to_i
    DEFAULT_PASS = ENV['REDIS_PASSWORD'] || nil
    DEFAULT_DB   = (ENV['REDIS_DB'] || 0).to_i
  end
end