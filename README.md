<div align="center">
  <h1 align="center">isoAutomate Ruby SDK</h1>
  <p align="center">
    <b>Enterprise-Grade Browser Orchestration for Ruby</b>
  </p>

  <a href="https://opensource.org/licenses/MIT">
    <img src="https://img.shields.io/badge/License-MIT-green.svg" alt="License">
  </a>
  <a href="https://isoautomate.com/docs">
    <img src="https://img.shields.io/badge/Docs-isoautomate.com-blue.svg" alt="Documentation">
  </a>
</div>

---

## Introduction

The **isoAutomate Ruby SDK** provides a high-level, idiomatic Ruby client for controlling remote browsers via **isoFleet**. It brings the full power of 120+ SeleniumBase-style actions to the Ruby ecosystem, optimized for high-performance automation.

- **Idiomatic Ruby**: Pure Ruby implementation using modern syntax.
- **Stealth First**: Native support for OS-level GUI interactions and bot-bypass.
- **120+ Actions**: Complete parity with Python, Go, and Java SDKs.
- **Automated Assertions**: Failure screenshots are automatically captured and saved locally.

---

## Installation

Add this line to your application's `Gemfile`:

```ruby
gem 'isoautomate'
```

And then execute:
```bash
$ bundle install
```

Or install it directly via:
```bash
$ gem install isoautomate
```

## Configuration
The SDK automatically detects configuration from your environment or a .env file:
```ini
REDIS_HOST=localhost
REDIS_PORT=6379
REDIS_PASSWORD=your_password
REDIS_DB=0
```

## Usage Example
```Ruby
require 'isoautomate'

# The client uses Redis to communicate with your browser workers
client = IsoAutomate::Client.new

begin
  # 1. Acquire a browser session
  client.acquire("chrome", record: true)

  # 2. Perform actions
  client.open_url("[https://example.com](https://example.com)")
  client.type("#search", "isoAutomate")
  client.click(".submit-btn")

  # 3. Use built-in assertions (saves screenshot on failure)
  client.assert_text("Results", "h1")

  puts "Session Video: #{client.video_url}"
ensure
  # Always release the browser back to the pool
  client.release
end
```

## Core Capabilities
**MFA Handling**
Generate and enter TOTP codes instantly.
```Ruby
code = client.get_mfa_code("YOUR_SECRET_KEY")
client.type("#otp-input", code)
```

**Stealth & OS-Level Control**
Bypass detection using real OS-level events.
```Ruby
client.gui_click_element("#captcha-checkbox")
client.gui_write("Typing like a human...")
```

**Session Persistance**
Maintain logins by saving and loading cookie states.
```Ruby
client.save_cookies("session.json")
client.load_cookies("session.json")
```
## License
MIT License - Copyright (c) 2026 isoAutomate