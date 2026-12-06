const { test, expect } = require('@playwright/test');

test('NF-03 admin pages cannot be opened without logging in', async ({ page }) => {
  await page.goto('/admin/rooms');

  // sent to the login form, no admin data on screen
  await expect(page).toHaveURL(/\/admin$/);
  await expect(page.locator('#username')).toBeVisible();
  await expect(page.locator('#password')).toBeVisible();
  await expect(page.getByText('Room #')).toHaveCount(0);
  await expect(page.getByRole('button', { name: 'Create' })).toHaveCount(0);
});
