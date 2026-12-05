# Playwright Automation Suite (Bonus)

Automated end-to-end UI tests for `https://automationintesting.online/` covering 3 high-priority regression scenarios from `test-cases/test-cases.xlsx`.

## Setup
1. Install dependencies:
   ```bash
   npm install
   npx playwright install chromium
   ```
2. Configure environment variables (copy `.env.example` to `.env` and fill in the sandbox credentials; never commit `.env`):
   ```bash
   cp .env.example .env
   ```
3. Run tests:
   ```bash
   npx playwright test
   ```

## Automated Test Cases
- **TC-12:** Public Single Room 3-night price calculation (`£100 x 3 + £25 + £15 = £340`).
- **TC-06:** Public Contact Us form submission and confirmation banner.
- **TC-14:** Admin login via environment variables and rooms table visibility check.
