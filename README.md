<<<<<<< HEAD
# Birthday Reminder

PowerShell script CSV file check karke aaj ke birthdays Slack par bhejti hai.

## Files

- `birthday_reminder/check-birthday.ps1` — birthday check aur Slack notification
- `friendbday.csv` — dummy birthday data, DD-MM-YYYY format

## Azure DevOps Classic Pipeline

1. Azure DevOps mein pipeline ke Variables section mein `SLACK_WEBHOOK_URL` add karo.
2. Webhook URL value paste karo aur **Keep this value secret** select karo.
3. PowerShell task add karo.
4. Script Path set karo:

   `birthday_reminder/check-birthday.ps1`

5. PowerShell task ke Environment Variables mein add karo:

   `SLACK_WEBHOOK_URL=$(SLACK_WEBHOOK_URL)`

6. Pipeline save karke manually run karo. Daily run ke liye Triggers mein schedule set karo.

Webhook URL ko script ya CSV mein mat likho, aur repository mein commit mat karo.
=======
# Vistara-Birthday-Alert
birthday alret
>>>>>>> 12e7bdb08a047b78521b199d1ac27b9c1680f8fe
