const { test, expect } = require('@playwright/test');

// Shared demo site: other testers book rooms too, so pick a random night
// far in the future instead of a fixed date that might already be taken.
function randomNight() {
  const d = new Date();
  d.setDate(d.getDate() + 200 + Math.floor(Math.random() * 300));
  const next = new Date(d);
  next.setDate(next.getDate() + 1);
  const iso = (x) => x.toISOString().slice(0, 10);
  return { checkin: iso(d), checkout: iso(next) };
}

async function openReservation(page, { checkin, checkout }) {
  await page.goto(`/reservation/1?checkin=${checkin}&checkout=${checkout}`);
  await page.locator('#doReservation').click();
}

test('F-01 book a free room with valid details', async ({ page }) => {
  const dates = randomNight();
  await openReservation(page, dates);

  await page.locator('input[name="firstname"]').fill('Test');
  await page.locator('input[name="lastname"]').fill('Guest');
  await page.locator('input[name="email"]').fill('test.guest@example.com');
  await page.locator('input[name="phone"]').fill('07700900123');
  await page.getByRole('button', { name: 'Reserve Now' }).click();

  await expect(page.getByText('Booking Confirmed')).toBeVisible();
  // the confirmation must show the dates we asked for, not just any text
  await expect(page.getByText(`${dates.checkin} - ${dates.checkout}`)).toBeVisible();
});

test('N-01 empty booking form is rejected with validation errors', async ({ page }) => {
  await openReservation(page, randomNight());
  await page.getByRole('button', { name: 'Reserve Now' }).click();

  const errors = page.locator('.alert-danger li');
  await expect(errors).toContainText([
    'Firstname should not be blank',
    'Lastname should not be blank',
  ]);
  await expect(page.getByText('Booking Confirmed')).toHaveCount(0);
});
