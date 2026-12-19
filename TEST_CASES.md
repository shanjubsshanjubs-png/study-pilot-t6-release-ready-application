# StudyPilot - Manual test cases

Fill in the **Result** column (Pass or Fail) while you test.

| ID | Area | Steps | Expected result | Result |
|----|------|-------|-----------------|--------|
| TC01 | Onboarding | Open the app, swipe through 3 pages, tap Get started | Login screen appears | |
| TC02 | Login | Tap Log in with empty fields | "Email is required" and "Password is required" | |
| TC03 | Login | Use student@demo.com with a wrong password | "Incorrect email or password" | |
| TC04 | Login | Use student@demo.com / 123456 | Student home with 5 tabs | |
| TC05 | Roles | Log in as mentor@demo.com | Mentor dashboard with 3 tabs | |
| TC06 | Register | Create an account with mismatched passwords | "Passwords do not match" | |
| TC07 | Tasks | Add a task with an empty title | "Title is required" | |
| TC08 | Tasks | Add a valid task | Task appears in the list and Home stats update | |
| TC09 | Tasks | Swipe a task left, tap Undo | Task is restored | |
| TC10 | Offline storage | Add a task, reload the page (F5) | Task is still there | |
| TC11 | Sync | Turn on Work offline, add a task | Pill shows "Offline - 1 change(s) saved on this device" | |
| TC12 | Sync | Turn Work offline off | Pill shows "All changes synced" | |
| TC13 | Server | Open Server tasks with Wi-Fi off | Error message with Try again | |
| TC14 | Reminders | Add a task due in 10 minutes | Reminder banner and bell badge | |
| TC15 | AI assistant | Tap "Plan my day" | Plan listing tasks due today or tomorrow | |
| TC16 | AI assistant | Ask "What is overdue?" | Lists overdue tasks or says there are none | |
| TC17 | Logout | Profile > Log out > confirm | Login screen appears | |
