/**
 * Keyboard Navigation Test for Todo App
 * Tests arrow key navigation between tasks
 */

import { test, expect } from '@playwright/test';

test.describe('Keyboard Navigation', () => {
  test.beforeEach(async ({ page }) => {
    // Navigate to the app
    await page.goto('http://localhost:5173');

    // Wait for the app to load
    await page.waitForSelector('.todo-app');

    // Clear existing todos by clicking delete buttons for completed items
    await page.waitForTimeout(1000);

    // Create test todos
    await page.click('text=Add Task');

    const todoInputs = [
      'Task 1 - First task',
      'Task 2 - Second task',
      'Task 3 - Third task',
      'Task 4 - Fourth task',
      'Task 5 - Fifth task'
    ];

    for (const todoText of todoInputs) {
      const input = page.locator('.new-input input');
      await input.fill(todoText);
      await input.press('Enter');
      await page.waitForTimeout(500);
    }
  });

  test('navigate tasks with arrow keys - down arrow', async ({ page }) => {
    // Start with no task focused
    await page.keyboard.press('ArrowDown');

    // First task should be focused (highlighted)
    const firstTask = page.locator('.task-item').first();
    await expect(firstTask).toHaveClass(/focused/);

    // Press ArrowDown to move to second task
    await page.keyboard.press('ArrowDown');
    const secondTask = page.locator('.task-item').nth(1);
    await expect(secondTask).toHaveClass(/focused/);
    await expect(firstTask).not.toHaveClass(/focused/);

    // Press ArrowDown to move to third task
    await page.keyboard.press('ArrowDown');
    const thirdTask = page.locator('.task-item').nth(2);
    await expect(thirdTask).toHaveClass(/focused/);
    await expect(secondTask).not.toHaveClass(/focused/);

    // Press ArrowDown to move to fourth task
    await page.keyboard.press('ArrowDown');
    const fourthTask = page.locator('.task-item').nth(3);
    await expect(fourthTask).toHaveClass(/focused/);
    await expect(thirdTask).not.toHaveClass(/focused/);

    // Press ArrowDown to move to fifth task (last task)
    await page.keyboard.press('ArrowDown');
    const fifthTask = page.locator('.task-item').nth(4);
    await expect(fifthTask).toHaveClass(/focused/);
    await expect(fourthTask).not.toHaveClass(/focused/);

    // Press ArrowDown again - should stay on last task
    await page.keyboard.press('ArrowDown');
    await expect(fifthTask).toHaveClass(/focused/);
  });

  test('navigate tasks with arrow keys - up arrow', async ({ page }) => {
    // Start with no task focused
    await page.keyboard.press('ArrowDown');

    // First task should be focused
    const firstTask = page.locator('.task-item').first();
    await expect(firstTask).toHaveClass(/focused/);

    // Press ArrowDown multiple times to get to the last task
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('ArrowDown');

    // Now on last task
    const lastTask = page.locator('.task-item').nth(4);
    await expect(lastTask).toHaveClass(/focused/);

    // Press ArrowUp to move to fourth task
    await page.keyboard.press('ArrowUp');
    const fourthTask = page.locator('.task-item').nth(3);
    await expect(fourthTask).toHaveClass(/focused/);
    await expect(lastTask).not.toHaveClass(/focused/);

    // Press ArrowUp to move to third task
    await page.keyboard.press('ArrowUp');
    const thirdTask = page.locator('.task-item').nth(2);
    await expect(thirdTask).toHaveClass(/focused/);
    await expect(fourthTask).not.toHaveClass(/focused/);

    // Press ArrowUp to move to second task
    await page.keyboard.press('ArrowUp');
    const secondTask = page.locator('.task-item').nth(1);
    await expect(secondTask).toHaveClass(/focused/);
    await expect(thirdTask).not.toHaveClass(/focused/);

    // Press ArrowUp to move to first task
    await page.keyboard.press('ArrowUp');
    await expect(firstTask).toHaveClass(/focused/);
    await expect(secondTask).not.toHaveClass(/focused/);

    // Press ArrowUp again - should stay on first task
    await page.keyboard.press('ArrowUp');
    await expect(firstTask).toHaveClass(/focused/);
  });

  test('arrow keys do nothing when search input is focused', async ({ page }) => {
    // Focus search input
    await page.keyboard.press('/');
    await expect(page.locator('.search-input input')).toBeFocused();

    // Press ArrowDown - should not focus any task (input remains focused)
    await page.keyboard.press('ArrowDown');
    await expect(page.locator('.search-input input')).toBeFocused();

    // No task should be focused
    const tasks = page.locator('.task-item');
    const focusedCount = await tasks.filter({ hasClass: 'focused' }).count();
    await expect(focusedCount).toBe(0);
  });

  test('arrow keys work after creating a new task', async ({ page }) => {
    // Create a new task
    const input = page.locator('.new-input input');
    await input.fill('New task after navigation');
    await input.press('Enter');
    await page.waitForTimeout(500);

    // Press ArrowDown to focus the new task (should be last)
    await page.keyboard.press('ArrowDown');
    const lastTask = page.locator('.task-item').last();
    await expect(lastTask).toHaveClass(/focused/);
    await expect(lastTask).toContainText('New task after navigation');
  });

  test('arrow keys do not navigate to completed tasks', async ({ page }) => {
    // Complete the third task
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('ArrowDown'); // Now on third task

    // Press 'E' to complete it
    await page.keyboard.press('e');
    await page.waitForTimeout(500);

    // Navigate away from it
    await page.keyboard.press('ArrowDown');

    // Navigate back up
    await page.keyboard.press('ArrowUp');
    const fourthTask = page.locator('.task-item').nth(3); // Should now be third
    await expect(fourthTask).toHaveClass(/focused/);

    // Navigate up to second task
    await page.keyboard.press('ArrowUp');
    const secondTask = page.locator('.task-item').nth(1);
    await expect(secondTask).toHaveClass(/focused/);
  });
});
