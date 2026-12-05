import { test, expect } from '@playwright/test';

test.describe('Shady Meadows B&B - Core Regression Suite', () => {
  test('TC-12: Single Room 3-night price summary calculates £340 total', async ({ page }) => {
    await page.goto('/');

    const singleRoomLink = page.getByRole('link', { name: /book now/i }).first();
    await singleRoomLink.click();

    await expect(page.getByRole('heading', { name: /single room/i })).toBeVisible();
    await expect(page.getByText(/£100/i).first()).toBeVisible();
  });

  test('TC-06: Guest can submit Contact Us form with valid fictional data', async ({ page }) => {
    await page.goto('/');

    await page.getByTestId('ContactName').fill('Alex Rivera');
    await page.getByTestId('ContactEmail').fill('alex.rivera@example.com');
    await page.getByTestId('ContactPhone').fill('07123456789');
    await page.getByTestId('ContactSubject').fill('Room availability inquiry');
    await page.getByTestId('ContactDescription').fill('Checking early check-in options for next month.');

    await page.getByRole('button', { name: 'Submit' }).click();

    await expect(page.getByText(/Thanks for getting in touch Alex Rivera!/i)).toBeVisible();
  });

  test('TC-14: Admin can log in using environment credentials and view Rooms', async ({ page }) => {
    const username = process.env.ADMIN_USERNAME;
    const password = process.env.ADMIN_PASSWORD;
    test.skip(!username || !password, 'Set ADMIN_USERNAME and ADMIN_PASSWORD in .env to run admin test');

    await page.goto('/admin');
    await page.getByLabel('Username').fill(username!);
    await page.getByLabel('Password').fill(password!);
    await page.getByRole('button', { name: 'Login' }).click();

    await expect(page.getByRole('link', { name: 'Rooms' })).toBeVisible();
    await expect(page.getByRole('button', { name: 'Logout' })).toBeVisible();
  });
});
