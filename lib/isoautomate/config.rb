module Isoautomate
  # Redis Keys
  REDIS_PREFIX = "ISOAUTOMATE:"
  WORKERS_SET = "#{REDIS_PREFIX}workers"

  # File System Paths
  SCREENSHOT_FOLDER = "screenshots"
  ASSERTION_FOLDER = File.join(SCREENSHOT_FOLDER, "failures")

  # Defaults (Left nil to force explicit or ENV configuration)
  DEFAULT_REDIS_HOST = nil
  DEFAULT_REDIS_PORT = nil
  DEFAULT_REDIS_PASSWORD = nil
  DEFAULT_REDIS_DB = 0
end