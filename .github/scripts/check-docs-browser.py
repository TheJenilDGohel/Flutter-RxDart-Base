"""Real browser smoke of static GitHub Pages subpath (desktop and mobile)."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from tempfile import TemporaryDirectory
from threading import Thread
import os
import sys
from playwright.sync_api import sync_playwright, expect

site = Path(sys.argv[1] if len(sys.argv) > 1 else "site").resolve()
class Quiet(SimpleHTTPRequestHandler):
    def log_message(self, *_):
        pass

with TemporaryDirectory() as tmp:
    (Path(tmp) / "Flutter-RxDart-Base").symlink_to(site, target_is_directory=True)
    server = ThreadingHTTPServer(("127.0.0.1", 0), partial(Quiet, directory=tmp))
    Thread(target=server.serve_forever, daemon=True).start()
    base = f"http://127.0.0.1:{server.server_port}/Flutter-RxDart-Base/"
    try:
        with sync_playwright() as pw:
            path = os.environ.get("DOCS_CHROME_PATH")
            opts = {"headless": True, "args": ["--no-sandbox", "--disable-dev-shm-usage"]}
            if path:
                opts["executable_path"] = path
            else:
                # ubuntu-latest hosted runners provide Google Chrome.
                opts["channel"] = "chrome"
            browser = pw.chromium.launch(**opts)
            desktop = browser.new_context(viewport={"width": 1440, "height": 900},
                                          color_scheme="light",
                                          permissions=["clipboard-read", "clipboard-write"])
            page = desktop.new_page()
            page.set_default_timeout(15000)
            assert page.goto(base).status == 200
            expect(page.locator(".rx-hero h1")).to_contain_text("Flutter RxDart Base")
            assert page.evaluate("document.documentElement.scrollWidth <= innerWidth + 1")
            toggle = page.locator('label[title="Switch to dark mode"]')
            expect(toggle).to_be_visible()
            toggle.click()
            page.wait_for_function("document.body.getAttribute('data-md-color-scheme') === 'slate'")

            # Material search runs against the built local index, not a third-party service.
            query = page.locator("input.md-search__input")
            expect(query).to_be_visible()
            query.click()
            query.press_sequentially("snap logger", delay=100)
            result = page.locator('a.md-search-result__link[href*="packages/snap_logger"]').first
            expect(result).to_be_visible(timeout=15000)
            result.click()
            page.wait_for_url("**/packages/snap_logger/**")
            expect(page.locator("article h1")).to_contain_text("snap_logger")
            assert page.reload().status == 200, "Direct deep-route reload failed"

            # Verify a real code-copy control and clipboard result on the guide.
            assert page.goto(base + "getting-started/").status == 200
            copy = page.locator("button[data-clipboard-target], button.md-code__button").first
            expect(copy).to_be_attached()
            copy.click(force=True)
            page.wait_for_function("navigator.clipboard.readText().then(s => s.includes('flutter --version'))")
            print("Desktop: home, dark mode, functional search, deep reload, code copy passed")
            desktop.close()

            mobile = browser.new_context(viewport={"width": 390, "height": 844}, color_scheme="light",
                                         is_mobile=True, has_touch=True)
            page = mobile.new_page()
            assert page.goto(base).status == 200
            expect(page.locator(".rx-hero h1")).to_be_visible()
            assert page.evaluate("document.documentElement.scrollWidth <= innerWidth + 1"), "Mobile overflow"
            page.locator('label.md-header__button[for="__drawer"]').click()
            expect(page.locator("#__drawer")).to_be_checked()
            nav = page.locator('nav.md-nav--primary a[href="getting-started/"]:visible').first
            expect(nav).to_be_visible()
            nav.click()
            page.wait_for_url("**/getting-started/")
            expect(page.locator("article h1")).to_contain_text("Get started")
            assert page.reload().status == 200
            assert page.evaluate("document.documentElement.scrollWidth <= innerWidth + 1"), "Guide mobile overflow"
            print("Mobile: responsive width, drawer navigation and direct reload passed")
            browser.close()
    finally:
        server.shutdown()
