$ErrorActionPreference = 'Stop'

# CSV file project ke main folder mein hai
$csvPath = Join-Path $PSScriptRoot '..\friendbday.csv'
$webhookUrl = $env:SLACK_WEBHOOK_URL

if ([string]::IsNullOrWhiteSpace($webhookUrl)) {
    Write-Error 'SLACK_WEBHOOK_URL set nahi hai. Azure pipeline mein ise secret variable banao.'
    exit 1
}

if (-not (Test-Path -LiteralPath $csvPath -PathType Leaf)) {
    Write-Error "CSV file nahi mili: $csvPath"
    exit 1
}

try {
    $today = Get-Date
    $birthdays = Import-Csv -LiteralPath $csvPath

    if (-not $birthdays) {
        Write-Error 'CSV khaali hai.'
        exit 1
    }

    $columns = $birthdays[0].PSObject.Properties.Name
    if (($columns -notcontains 'Name') -or ($columns -notcontains 'Birthday')) {
        Write-Error 'CSV mein Name aur Birthday columns hone chahiye.'
        exit 1
    }

    $todaysBirthdays = @(
        foreach ($person in $birthdays) {
            if ([string]::IsNullOrWhiteSpace($person.Name) -or
                [string]::IsNullOrWhiteSpace($person.Birthday)) {
                continue
            }

            $birthdayDate = [datetime]::MinValue
            $validDate = [datetime]::TryParseExact(
                $person.Birthday.Trim(),
                'dd-MM-yyyy',
                [System.Globalization.CultureInfo]::InvariantCulture,
                [System.Globalization.DateTimeStyles]::None,
                [ref]$birthdayDate
            )

            if (-not $validDate) {
                throw "Date galat hai: $($person.Birthday). Format DD-MM-YYYY rakho."
            }

            if (($birthdayDate.Day -eq $today.Day) -and
                ($birthdayDate.Month -eq $today.Month)) {
                $person.Name.Trim()
            }
        }
    )

    if ($todaysBirthdays.Count -eq 0) {
        Write-Output "Aaj ($($today.ToString('dd-MM'))) kisi ka birthday nahi hai."
        exit 0
    }

    $nameLines = ($todaysBirthdays | ForEach-Object { "• $_" }) -join "`n"
    $message = "🎂 Birthday reminder for today!`n$nameLines"
    $payload = @{ text = $message } | ConvertTo-Json -Compress

    Invoke-RestMethod `
        -Uri $webhookUrl `
        -Method Post `
        -ContentType 'application/json; charset=utf-8' `
        -Body ([System.Text.Encoding]::UTF8.GetBytes($payload)) |
        Out-Null

    Write-Output "SUCCESS: Slack par $($todaysBirthdays.Count) birthday(s) bheje."
}
catch {
    Write-Error "Birthday reminder fail hua: $($_.Exception.Message)"
    exit 1
}