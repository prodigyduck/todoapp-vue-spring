# Keyboard Navigation Test Scenario

## Manual Test Steps

### Prerequisites
- Open browser to `http://localhost:5173` or `http://100.100.153.74:5173`
- Ensure you have at least 3-5 active todos in the list

### Test 1: Arrow Down Navigation
1. **Initial State**: No task should be focused (highlighted)
2. Press `↓` (Arrow Down) key
   - ✅ **Expected**: First task should be highlighted with blue border
3. Press `↓` again
   - ✅ **Expected**: Second task should be highlighted, first task unhighlighted
4. Press `↓` twice more
   - ✅ **Expected**: Fourth task should be highlighted
5. Press `↓` again
   - ✅ **Expected**: Last task should be highlighted
6. Press `↓` one more time
   - ✅ **Expected**: Should stay on the last task (not go beyond)

### Test 2: Arrow Up Navigation
1. Navigate to the last task using `↓` (or press `↓` multiple times)
2. Press `↑` (Arrow Up)
   - ✅ **Expected**: Second-to-last task should be highlighted
3. Press `↑` twice more
   - ✅ **Expected**: Third task should be highlighted
4. Press `↑` until you reach the first task
   - ✅ **Expected**: First task should be highlighted
5. Press `↑` one more time
   - ✅ **Expected**: Should stay on the first task (not go beyond)

### Test 3: Arrow Keys Don't Work in Inputs
1. Press `/` key to focus search input
   - ✅ **Expected**: Search input should have focus
2. Press `↓` key
   - ✅ **Expected**: No task should be highlighted, search input remains focused
3. Press `Esc` to unfocus
4. Press `N` key to focus new task input
5. Type something, then press `↓`
   - ✅ **Expected**: Should NOT navigate to tasks (input remains focused)
6. Press `Esc` to unfocus
7. Now press `↓`
   - ✅ **Expected**: First task should be highlighted

### Test 4: Complete Task and Navigate Around It
1. Navigate to the third task using `↓` or `↑`
2. Press `E` key to complete it
   - ✅ **Expected**: Task moves to Completed section
3. Press `↓` to move to next task
   - ✅ **Expected**: Fourth task is now highlighted (which was originally fifth)
4. Press `↑` to go back
   - ✅ **Expected**: Second task is highlighted (third was completed)
5. Press `↓` to go to the task after second
   - ✅ **Expected**: Fourth task is highlighted

### Test 5: Create New Task and Navigate to It
1. Press `N` to focus new task input
2. Type "New test task"
3. Press `Enter`
   - ✅ **Expected**: Task is created, input clears
4. Press `Esc` to unfocus input
5. Press `↓`
   - ✅ **Expected**: The newly created task should be highlighted (last task)

### Test 6: Navigate in Filtered List
1. Press `/` to focus search input
2. Type a search term that filters the list (e.g., "task")
3. Press `Esc` to unfocus
4. Press `↓`
   - ✅ **Expected**: First matching task in filtered list is highlighted
5. Press `↓` again
   - ✅ **Expected**: Second matching task is highlighted
6. Press `/` again and clear search
7. Press `Esc` to unfocus
8. Press `↓`
   - ✅ **Expected**: First task in full list is highlighted

### Test 7: Keyboard Shortcuts with Focused Task
1. Navigate to any task using `↓` or `↑`
2. Press `E`
   - ✅ **Expected**: Task is completed and moves to Completed section
3. Navigate to another task
4. Press `S`
   - ✅ **Expected**: Task star toggles on/off
5. Press `D`
   - ✅ **Expected**: Task's My Day toggles on/off
6. Press `Enter`
   - ✅ **Expected**: Detail panel opens
7. Press `Esc` to close detail panel
8. Press `Backspace` (or `Delete`)
   - ✅ **Expected**: Task is deleted

## Success Criteria

- ✅ Arrow keys navigate between active (non-completed) tasks only
- ✅ Arrow keys do NOT work when any input field is focused
- ✅ Up arrow stops at the first task (doesn't wrap)
- ✅ Down arrow stops at the last task (doesn't wrap)
- ✅ Navigation works with filtered lists (search results)
- ✅ Focus highlight is visually clear (blue border)
- ✅ All existing keyboard shortcuts still work (E, S, D, N, /, Esc, Enter, Backspace)

## Visual Indicators

When a task is focused:
- Light blue border around the task item
- Slight elevation (shadow effect)
- The task is visually distinct from others

Check the Hints Bar at the bottom:
- Should show `↑ ↓ Navigate` along with other shortcuts
