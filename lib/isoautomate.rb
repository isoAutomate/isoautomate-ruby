require 'redis'
require 'json'
require 'securerandom'
require 'fileutils'
require 'base64'

# Load internal components
require_relative 'isoautomate/version'
require_relative 'isoautomate/config'
require_relative 'isoautomate/client'

module IsoAutomate
  # This serves as a namespace for your SDK
end