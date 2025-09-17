$logfilePath = "D:\Recorded_class\Automating_user_management_project\user_management_log.txt"
$reportPath = "D:\Recorded_class\Automating_user_management_project\user_report.csv"

# Function to log actions
function Analyze-Log {
    param(
        [string]$logfilePath,
        [string]$dateFilter = "",
        [string]$timefilter =""
    )

    $logEntries = Get-Content $logfilePath |Where-Object{
        if ($dateFilter -ne "") {
            $_ -match $dateFilter
        } elseif ($timeFilter -ne "") {
            $_ -match "$timeFilter"
        } else {
            $true
        }
    }
    $logSummary = @()
    foreach ($entry in $logEntries) {
        $date = ($log -split ' ')[0]
        $time = ($log -split ' ')[1]
        $description = ($log -split ' - ')[1] # Extract the description part
        $logSummary += [PSCustomObject]@{
            Date = $date
            Time = $time
            Description = $description
            }
        }

        # Return log summary
        return $logSummary
    }
# Generate CSV report
$dateFilter = "" # You can provider your date filter here
$timeFilter = "" # You can provide your time filter here

$analysislogResults = Analyze-Log -logfilePath $logfilePath -dateFilter $dateFilter -timeFilter $timeFilter
$analysislogResults | Export-Csv -Path $reportPath -NoTypeInformation
write-Host "Log analysis report generated at $reportPath"
