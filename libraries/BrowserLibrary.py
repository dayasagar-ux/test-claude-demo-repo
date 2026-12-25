"""Selenium WebDriver keywords for Robot Framework.

This is the only file that imports Selenium. Locators are written as
"id=user-name" or as a CSS selector.
"""

import logging
import time
from pathlib import Path

from robot.api import logger
from robot.api.types import Secret
from robot.libraries.BuiltIn import BuiltIn
from selenium import webdriver
from selenium.common.exceptions import (
    ElementClickInterceptedException,
    StaleElementReferenceException,
    TimeoutException,
)
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import Select, WebDriverWait

# Selenium logs every request body at DEBUG, including typed passwords, and
# Robot would copy that into output.xml when run with --loglevel DEBUG or TRACE.
logging.getLogger("selenium").setLevel(logging.INFO)


class BrowserLibrary:
    # One instance for the whole run, so there is never more than one driver.
    ROBOT_LIBRARY_SCOPE = "GLOBAL"

    def __init__(self):
        self._driver = None
        self._timeout = None  # set by open_browser_session
        self._step_delay = 0

    # Browser lifecycle

    def open_browser_session(
        self,
        headless: bool = False,
        timeout: float = 10,
        blocked_urls=(),
        page_load: str = "normal",
        step_delay: float = 0,
    ):
        """Starts Chrome. Fails if a session is already open.

        blocked_urls: URL patterns (* is a wildcard) that Chrome will not load.
        page_load: "normal" waits for images too; "eager" only for the page itself.
        step_delay: seconds to pause at each step so a person can watch. It also
        outlines the element in use. Leave it at 0 for normal runs.
        """
        if self._driver is not None:
            raise RuntimeError("A browser session is already open. Close it first.")
        options = webdriver.ChromeOptions()
        options.page_load_strategy = page_load
        if headless:
            options.add_argument("--headless=new")
        options.add_argument("--window-size=1366,900")
        # Stops Chrome's password popups from covering the page under test.
        options.add_experimental_option(
            "prefs",
            {
                "credentials_enable_service": False,
                "profile.password_manager_enabled": False,
                "profile.password_manager_leak_detection": False,
            },
        )
        self._timeout = timeout
        self._step_delay = step_delay
        self._driver = webdriver.Chrome(options=options)
        if blocked_urls:
            self._driver.execute_cdp_cmd("Network.enable", {})
            self._driver.execute_cdp_cmd(
                "Network.setBlockedURLs", {"urls": list(blocked_urls)}
            )

    def close_browser_session(self):
        """Quits Chrome. Does nothing if no session is open."""
        if self._driver is None:
            return
        self._pause()  # leaves the last page on screen
        try:
            self._driver.quit()
        finally:
            self._driver = None

    # Actions

    def go_to_url(self, url: str):
        self._current.get(url)
        self._pause()

    def input_into(self, locator: str, value: str | Secret):
        """Clears the field and types the value."""
        text = value.value if isinstance(value, Secret) else value
        element = self._wait(EC.element_to_be_clickable(self._by(locator)), locator)
        self._show(element)
        element.clear()
        element.send_keys(text)
        self._pause()

    def click_on(self, locator: str):
        def click(driver):
            element = EC.element_to_be_clickable(self._by(locator))(driver)
            if not element:
                return False
            self._show(element)
            element.click()
            return True

        # No pause afterwards: some messages vanish quickly. The next step pauses.
        self._wait(click, locator)

    def choose_option(self, locator: str, value: str):
        """Selects a drop-down option by its value attribute."""
        element = self._wait(EC.element_to_be_clickable(self._by(locator)), locator)
        self._show(element)
        Select(element).select_by_value(value)
        self._pause()

    def upload_file(self, locator: str, path: str):
        """Chooses a file in a file input."""
        element = self._wait(EC.presence_of_element_located(self._by(locator)), locator)
        self._show(element)
        element.send_keys(str(Path(path).resolve()))
        self._pause()

    def accept_alert(self):
        """Waits for a browser dialog and presses OK."""
        alert = self._wait(EC.alert_is_present(), "browser dialog")
        self._pause()
        alert.accept()
        self._pause()

    # Reading the page. Assertions stay in the .robot files.

    def read_text(self, locator: str) -> str:
        def text(driver):
            element = EC.visibility_of_element_located(self._by(locator))(driver)
            return element if element and element.text else False

        element = self._wait(text, locator)
        shown = element.text  # read before pausing, in case the message vanishes
        self._show(element)
        return shown

    def read_all_texts(self, locator: str) -> list:
        def texts(driver):
            return [e.text for e in driver.find_elements(*self._by(locator))]

        return self._wait(texts, locator)

    def count_elements(self, locator: str) -> int:
        """Counts matches now, without waiting. Wait for the page first."""
        return len(self._current.find_elements(*self._by(locator)))

    def save_screenshot(self):
        """Saves a screenshot in the output folder and shows it in log.html."""
        if self._driver is None:
            logger.info("No browser is open, so there is no screenshot.")
            return
        output = Path(BuiltIn().get_variable_value("${OUTPUT_DIR}"))
        number = len(list(output.glob("selenium-screenshot-*.png"))) + 1
        name = f"selenium-screenshot-{number}.png"
        self._driver.save_screenshot(str(output / name))
        logger.info(f'<a href="{name}"><img src="{name}" width="800"></a>', html=True)

    # Helpers (names starting with _ are not exposed as keywords)

    @property
    def _current(self):
        if self._driver is None:
            raise RuntimeError("No browser session. Use Open Browser Session first.")
        return self._driver

    def _pause(self):
        if self._step_delay:
            time.sleep(self._step_delay)

    def _show(self, element):
        """When watching, scrolls to the element, outlines it and pauses."""
        if not self._step_delay:
            return
        self._current.execute_script(
            "arguments[0].scrollIntoView({block: 'center'});"
            "arguments[0].style.outline = '3px solid red';",
            element,
        )
        self._pause()

    def _by(self, locator):
        if locator.startswith("id="):
            return (By.ID, locator[3:])
        return (By.CSS_SELECTOR, locator)

    def _wait(self, condition, locator):
        wait = WebDriverWait(
            self._current,
            self._timeout,
            ignored_exceptions=[
                StaleElementReferenceException,
                ElementClickInterceptedException,
            ],
        )
        try:
            return wait.until(condition)
        except TimeoutException:
            raise AssertionError(
                f"Element '{locator}' was not ready after {self._timeout} seconds "
                f"on {self._current.current_url}"
            ) from None
