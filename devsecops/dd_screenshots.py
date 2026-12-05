"""Logs in to DefectDojo and saves screenshots of the aggregated findings."""
import os
from playwright.sync_api import sync_playwright

url = os.environ.get("DD_URL", "http://localhost:8080")
user = os.environ.get("DD_USER", "admin")
password = os.environ["DD_PASS"]
os.makedirs("screenshots", exist_ok=True)

pages = {
    "01-dashboard": "/dashboard",
    "02-products": "/product",
    "03-engagements": "/engagement",
    "04-all-findings": "/finding?page_size=100",
}

with sync_playwright() as p:
    browser = p.chromium.launch()
    page = browser.new_page(viewport={"width": 1600, "height": 1000})
    page.goto(f"{url}/login")
    page.fill("input[name=username]", user)
    page.fill("input[name=password]", password)
    page.click("button[type=submit], input[type=submit]")
    page.wait_for_load_state("networkidle")
    for name, path in pages.items():
        page.goto(url + path)
        page.wait_for_load_state("networkidle")
        page.screenshot(path=f"screenshots/{name}.png", full_page=True)
        print("saved", name)

    # Engagement detail page: one test per scanner, with finding counts
    page.goto(url + "/engagement")
    page.wait_for_load_state("networkidle")
    page.get_by_role("link", name="CI run", exact=False).first.click()
    page.wait_for_load_state("networkidle")
    page.screenshot(path="screenshots/05-tests-per-scanner.png", full_page=True)
    print("saved 05-tests-per-scanner", page.url)
    browser.close()
