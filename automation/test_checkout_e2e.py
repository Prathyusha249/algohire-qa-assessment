"""
End-to-End UI Automation Suite for SauceDemo (https://www.saucedemo.com)
Author: Tummala Prathyusha
Framework: Python + Playwright (Page Object Model)
"""

import pytest
from playwright.sync_api import Page, expect


class LoginPage:
    def __init__(self, page: Page):
        self.page = page
        self.username_input = page.locator("#user-name")
        self.password_input = page.locator("#password")
        self.login_button = page.locator("#login-button")
        self.error_banner = page.locator("[data-test='error']")

    def open(self):
        self.page.goto("https://www.saucedemo.com/")

    def login(self, username: str, password: str):
        self.username_input.fill(username)
        self.password_input.fill(password)
        self.login_button.click()


class InventoryPage:
    def __init__(self, page: Page):
        self.page = page
        self.cart_badge = page.locator(".shopping_cart_badge")
        self.cart_link = page.locator(".shopping_cart_link")

    def add_item_to_cart(self, item_slug: str):
        self.page.locator(f"#add-to-cart-{item_slug}").click()

    def open_cart(self):
        self.cart_link.click()


class CheckoutPage:
    def __init__(self, page: Page):
        self.page = page
        self.checkout_btn = page.locator("#checkout")
        self.first_name = page.locator("#first-name")
        self.last_name = page.locator("#last-name")
        self.postal_code = page.locator("#postal-code")
        self.continue_btn = page.locator("#continue")
        self.subtotal_label = page.locator(".summary_subtotal_label")
        self.tax_label = page.locator(".summary_tax_label")
        self.total_label = page.locator(".summary_total_label")
        self.finish_btn = page.locator("#finish")
        self.complete_header = page.locator(".complete-header")

    def proceed_to_checkout(self, fname: str, lname: str, zip_code: str):
        self.checkout_btn.click()
        self.first_name.fill(fname)
        self.last_name.fill(lname)
        self.postal_code.fill(zip_code)
        self.continue_btn.click()

    def finish_order(self):
        self.finish_btn.click()


def test_e2e_purchase_workflow(page: Page):
    """Verify valid login, multi-item cart addition, tax calculation, and order completion."""
    login_page = LoginPage(page)
    inventory_page = InventoryPage(page)
    checkout_page = CheckoutPage(page)

    # 1. Login as standard_user
    login_page.open()
    login_page.login("standard_user", "secret_sauce")
    expect(page).to_have_url("https://www.saucedemo.com/inventory.html")

    # 2. Add two items to cart and verify badge count
    inventory_page.add_item_to_cart("sauce-labs-backpack")
    inventory_page.add_item_to_cart("sauce-labs-bike-light")
    expect(inventory_page.cart_badge).to_have_text("2")

    # 3. Proceed to checkout and validate pricing math ($29.99 + $9.99 = $39.98 + $3.20 tax)
    inventory_page.open_cart()
    checkout_page.proceed_to_checkout("Prathyusha", "Tummala", "522413")
    expect(checkout_page.subtotal_label).to_contain_text("39.98")
    expect(checkout_page.tax_label).to_contain_text("3.20")
    expect(checkout_page.total_label).to_contain_text("43.18")

    # 4. Complete order and verify confirmation message
    checkout_page.finish_order()
    expect(checkout_page.complete_header).to_have_text("Thank you for your order!")


def test_locked_out_user_negative(page: Page):
    """Verify locked_out_user receives descriptive error message on login attempt."""
    login_page = LoginPage(page)
    login_page.open()
    login_page.login("locked_out_user", "secret_sauce")
    expect(login_page.error_banner).to_contain_text("Sorry, this user has been locked out.")
