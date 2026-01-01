module IsoAutomate
  class Client
    attr_reader :session, :video_url, :session_data

    def initialize(host: Config::DEFAULT_HOST, port: Config::DEFAULT_PORT, password: Config::DEFAULT_PASS, db: Config::DEFAULT_DB)
      @redis = Redis.new(host: host, port: port, password: password, db: db)
      @session = nil
      @video_url = nil
      @session_data = {}
    end

    # ---------------------------- Lifecycle ----------------------------

    def acquire(browser_type = "chrome", record: false)
      workers = @redis.smembers(Config::WORKERS_SET).shuffle
      workers.each do |worker|
        bid = @redis.spop("#{Config::REDIS_PREFIX}#{worker}:#{browser_type}:free")
        if bid
          @redis.sadd("#{Config::REDIS_PREFIX}#{worker}:#{browser_type}:busy", bid)
          @session = { browser_id: bid, worker: worker, browser_type: browser_type, record: record }
          send_command("start_recording", timeout: 5) if record
          return { "status" => "ok", "browser_id" => bid, "worker" => worker }
        end
      end
      raise "No browsers available for type: #{browser_type}"
    end

    def release
      return { "status" => "error", "error" => "not_acquired" } unless @session
      begin
        if @session[:record]
          res = send_command("stop_recording", timeout: 120)
          @video_url = res["video_url"]
        end
        @session_data = send_command("release_browser", timeout: 60)
      ensure
        @session = nil
      end
      @session_data
    end

    def close
      release if @session
      @redis.close
    end

    # ---------------------------- Core Messaging ----------------------------

    def send_command(action, args = {}, timeout: 60)
      raise "Browser session not acquired" unless @session
      task_id = SecureRandom.hex
      result_key = "#{Config::REDIS_PREFIX}result:#{task_id}"
      queue = "#{Config::REDIS_PREFIX}#{@session[:worker]}:tasks"

      payload = {
        task_id: task_id,
        browser_id: @session[:browser_id],
        worker_name: @session[:worker],
        browser_type: @session[:browser_type],
        action: action,
        args: args,
        result_key: result_key
      }

      @redis.rpush(queue, payload.to_json)
      start_time = Time.now
      while (Time.now - start_time) < timeout
        res = @redis.get(result_key)
        if res
          @redis.del(result_key)
          return JSON.parse(res)
        end
        sleep 0.05
      end
      raise "Timeout waiting for worker on action: #{action}"
    end

    # =========================================================================
    #  ACTION METHODS (120+ Mapped Actions)
    # =========================================================================

    # --- 1. Navigation & Setup ---
    def open_url(url) = send_command("open_url", { url: url })
    def reload(ignore_cache: true, script: nil) = send_command("reload", { ignore_cache: ignore_cache, script_to_evaluate: script })
    def refresh = send_command("refresh")
    def go_back = send_command("go_back")
    def go_forward = send_command("go_forward")
    def internalize_links = send_command("internalize_links")
    def get_navigation_history = send_command("get_navigation_history")

    # --- 2. Mouse Interaction ---
    def click(sel, timeout: nil) = send_command("click", { selector: sel, timeout: timeout })
    def double_click(sel) = send_command("double_click", { selector: sel })
    def right_click(sel) = send_command("right_click", { selector: sel })
    def hover(sel) = send_command("hover", { selector: sel })
    def click_if_visible(sel) = send_command("click_if_visible", { selector: sel })
    def click_visible_elements(sel, limit: 0) = send_command("click_visible_elements", { selector: sel, limit: limit })
    def click_nth_element(sel, n = 1) = send_command("click_nth_element", { selector: sel, number: n })
    def click_link(text) = send_command("click_link", { text: text })
    def mouse_click(sel) = send_command("mouse_click", { selector: sel })
    def nested_click(parent, sel) = send_command("nested_click", { parent_selector: parent, selector: sel })
    def click_with_offset(sel, x, y, center: false) = send_command("click_with_offset", { selector: sel, x: x, y: y, center: center })
    def drag_and_drop(drag, drop) = send_command("drag_and_drop", { drag_selector: drag, drop_selector: drop })

    # --- 3. Keyboard & Input ---
    def type(sel, text, timeout: nil) = send_command("type", { selector: sel, text: text, timeout: timeout })
    def press_keys(sel, text) = send_command("press_keys", { selector: sel, text: text })
    def send_keys(sel, text) = send_command("send_keys", { selector: sel, text: text })
    def set_value(sel, text) = send_command("set_value", { selector: sel, text: text })
    def clear(sel) = send_command("clear", { selector: sel })
    def clear_input(sel) = send_command("clear_input", { selector: sel })
    def submit(sel) = send_command("submit", { selector: sel })
    def focus(sel) = send_command("focus", { selector: sel })

    # --- 4. GUI / Stealth (PyAutoGUI logic) ---
    def gui_click_element(sel, timeframe: 0.25) = send_command("gui_click_element", { selector: sel, timeframe: timeframe })
    def gui_click_x_y(x, y, timeframe: 0.25) = send_command("gui_click_x_y", { x: x, y: y, timeframe: timeframe })
    def gui_click_captcha = send_command("gui_click_captcha")
    def solve_captcha = send_command("solve_captcha", timeout: 180)
    def gui_write(text) = send_command("gui_write", { text: text })
    def gui_press_keys(keys) = send_command("gui_press_keys", { keys: keys })

    # --- 5. Selects & Dropdowns ---
    def select_option_by_text(sel, text) = send_command("select_option_by_text", { selector: sel, text: text })
    def select_option_by_value(sel, value) = send_command("select_option_by_value", { selector: sel, value: value })
    def select_option_by_index(sel, idx) = send_command("select_option_by_index", { selector: sel, index: idx })

    # --- 6. Window & Tab Management ---
    def open_new_tab(url) = send_command("open_new_tab", { url: url })
    def open_new_window(url) = send_command("open_new_window", { url: url })
    def switch_to_tab(idx = -1) = send_command("switch_to_tab", { index: idx })
    def switch_to_window(idx = -1) = send_command("switch_to_window", { index: idx })
    def close_active_tab = send_command("close_active_tab")
    def maximize = send_command("maximize")
    def minimize = send_command("minimize")
    def tile_windows = send_command("tile_windows")

    # --- 7. Data Extraction (Getters) ---
    def get_text(sel = "body") = send_command("get_text", { selector: sel })["value"]
    def get_title = send_command("get_title")["value"]
    def get_current_url = send_command("get_current_url")["value"]
    def get_page_source = send_command("get_page_source")["value"]
    def get_html(sel = nil) = send_command("get_html", { selector: sel })["value"]
    def get_attribute(sel, attr) = send_command("get_attribute", { selector: sel, attribute: attr })["value"]
    def get_user_agent = send_command("get_user_agent")["value"]
    def element_visible?(sel) = send_command("is_element_visible", { selector: sel })["value"]
    def text_visible?(txt) = send_command("is_text_visible", { text: txt })["value"]
    def checked?(sel) = send_command("is_checked", { selector: sel })["value"]
    def online? = send_command("is_online")["value"]

    # --- 8. Cookies & Storage ---
    def get_all_cookies = send_command("get_all_cookies")["cookies"]
    def clear_cookies = send_command("clear_cookies")
    def save_cookies(path = "cookies.json")
      res = send_command("save_cookies")
      File.write(path, JSON.pretty_generate(res["cookies"])) if res["status"] == "ok"
    end
    def load_cookies(path = "cookies.json", list: nil)
      cookies = list || JSON.parse(File.read(path))
      send_command("load_cookies", { cookies: cookies })
    end
    def get_local_storage_item(key) = send_command("get_local_storage_item", { key: key })["value"]
    def set_local_storage_item(key, val) = send_command("set_local_storage_item", { key: key, value: val })
    def export_session = send_command("get_storage_state")
    def import_session(state) = send_command("set_storage_state", { state: state })

    # --- 9. Visuals & Highlights ---
    def highlight(sel) = send_command("highlight", { selector: sel })
    def flash(sel, duration: 1) = send_command("flash", { selector: sel, duration: duration })
    def remove_element(sel) = send_command("remove_element", { selector: sel })

    # --- 10. Advanced (MFA, Permissions, Scripting) ---
    def get_mfa_code(secret) = send_command("get_mfa_code", { totp_key: secret })["value"]
    def enter_mfa_code(sel, secret) = send_command("enter_mfa_code", { selector: sel, totp_key: secret })
    def grant_permissions(perms) = send_command("grant_permissions", { permissions: perms })
    def execute_script(js) = send_command("execute_script", { script: js })
    def block_urls(patterns) = send_command("block_urls", { patterns: patterns })

    # --- 11. Assertions (Commercial Grade) ---
    def assert_text(txt, sel = "html") = handle_assertion("assert_text", { text: txt, selector: sel })
    def assert_exact_text(txt, sel = "html") = handle_assertion("assert_exact_text", { text: txt, selector: sel })
    def assert_element(sel) = handle_assertion("assert_element", { selector: sel })
    def assert_element_present(sel) = handle_assertion("assert_element_present", { selector: sel })
    def assert_element_absent(sel) = handle_assertion("assert_element_absent", { selector: sel })
    def assert_title(title) = handle_assertion("assert_title", { title: title })
    def assert_url(url_part) = handle_assertion("assert_url", { url: url_part })
    def assert_attribute(sel, attr, val) = handle_assertion("assert_attribute", { selector: sel, attribute: attr, value: val })

    # --- 12. Scrolling & Waiting ---
    def scroll_to_bottom = send_command("scroll_to_bottom")
    def scroll_to_top = send_command("scroll_to_top")
    def scroll_into_view(sel) = send_command("scroll_into_view", { selector: sel })
    def scroll_down(amount = 25) = send_command("scroll_down", { amount: amount })
    def scroll_up(amount = 25) = send_command("scroll_up", { amount: amount })
    def sleep(sec) = send_command("sleep", { seconds: sec }, timeout: sec + 5)
    def wait_for_element(sel, timeout: nil) = send_command("wait_for_element", { selector: sel, timeout: timeout }, timeout: (timeout || 60) + 5)
    def wait_for_text(txt, sel = "html", timeout: nil) = send_command("wait_for_text", { text: txt, selector: sel, timeout: timeout }, timeout: (timeout || 60) + 5)
    def wait_for_network_idle = send_command("wait_for_network_idle")

    # --- 13. Screenshots, PDF & Frames ---
    def screenshot(path = nil, sel: nil)
      path ||= File.join(Config::SCREENSHOT_FOLDER, "#{Time.now.to_i}.png")
      res = send_command("save_screenshot", { name: "temp.png", selector: sel })
      save_b64(path, res["image_base64"])
    end
    def save_as_pdf(path = "doc.pdf")
      res = send_command("save_as_pdf")
      save_b64(path, res["pdf_base64"])
    end
    def switch_to_frame(sel) = send_command("switch_to_frame", { selector: sel })
    def switch_to_default_content = send_command("switch_to_default_content")
    def upload_file(sel, path) = send_command("upload_file", { selector: sel, file_path: path })

    # --- 14. Alerts & Viewport ---
    def accept_alert = send_command("accept_alert")
    def dismiss_alert = send_command("dismiss_alert")
    def get_alert_text = send_command("get_alert_text")["value"]
    def set_window_size(w, h) = send_command("set_window_size", { width: w, height: h })

    private

    def handle_assertion(action, args)
      args[:screenshot] = true
      res = send_command(action, args)
      if res["status"] == "fail"
        if res["screenshot_base64"]
          path = File.join(Config::ASSERTION_FOLDER, "FAIL_#{action}_#{Time.now.to_i}.png")
          save_b64(path, res["screenshot_base64"])
          puts " [Assertion Fail] Screenshot saved: #{path}"
        end
        raise "Assertion Failed: #{res['error']}"
      end
      true
    end

    def save_b64(path, b64)
      FileUtils.mkdir_p(File.dirname(path))
      File.open(path, "wb") { |f| f.write(Base64.decode64(b64)) }
    end
  end
end