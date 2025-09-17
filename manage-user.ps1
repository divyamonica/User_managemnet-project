#Reads the user,csv file
$users = Import-Csv -Path "d:\Recorded_class\Automating_user_management_project\user.csv"

$logfile = "d:\Recorded_class\Automating_user_management_project\user_management_log.txt"

#Function to log actions
function Log-Action {
    param (
        [string]$message
    )
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "$timestamp - $message"
    Add-Content -Path $logfile -Value $logEntry
}
# Reiterates through each user in the CSV file
foreach ($user in $users) {
    $username = $user.Username
    $password = $user.Password
    $role = $user.Role

    # Check if the user already exists
    $existingUser = Get-LocalUser -Name $username -ErrorAction SilentlyContinue

    if ($existingUser) {
        Log-Action "User '$username' already exists. Updating the account."

        Set-LocalUser -Name $username -Password (ConvertTo-SecureString $password -AsPlainText -Force) -ErrorAction Stop

        # Check if the particular user is part of 'Administrator' group or not
        $groupmembers = Get-LocalGroupMember -Group "Administrators" | Where-Object { $_.Name -eq $username }

        if (role -eq "Administrators") {
            if ($groupMembers -notcontains $username) {
                Add-LocalGroupMember -Group "Administrators" -Member $username
                Log-Action "User '$username' added to 'Administrators' group."
            } else {
                Log-Action "User '$username' is already a member of 'Administrators' group."
            }
        # Check if the particular user is part of 'Standardusers' group or not
        } elseif (role -eq "Standardusers") {
            if ($groupMembers -contains $username) {
                Remove-LocalGroupMember -Group "Administrators" -Member $username
                Log-Action "User '$username' removed from 'Administrators' group."
            } else {
                Log-Action "User '$username' is not a member of 'Administrators' group."
            }
        } else {}
            Log-Action "Creating new user '$username'."
        
            # Create the new user
            New-LocalUser -Name $username -Password (ConvertTo-SecureString $password -AsPlainText -Force) -FullName $username -Description "Created by script"
            New-LocalUser -Name "maxtern" -NoPassword
            New-LocalUser -Name "rob" -NoPassword
            New-LocalUser -Name "Anand" -NoPassword
            New-LocalUser -Name "Rajat" -NoPassword
            Log-Action "User '$username' created successfully."

            # Assignment to the roles now

            if ($role -eq "Administrator") {
                Add-LocalGroupMember -Group "Administrators" -Member $username
                Log-Action "User '$username' added to 'Administrators' group."
            } elseif ($role -eq "Standardusers") {
                Add-LocalGroupMember -Group "Users" -Member $username
                Log-Action "User '$username' is a standard user. No additional group assignment needed."
            } else {
                Log-Action "Role '$role' for user '$username' is not recognized. No group assignment made."
            }


        }
        # Create home directory for the user and set the permissions
        $homeDir = "C:\Users\$username"
        if (-not (Test-Path -Path $homeDir)) {
            New-Item -Path $homeDir -ItemType Directory
            Log-Action "Home directory '$homeDir' created for user '$username'."
        }
        # Set permissions for the home directory
        $acl = Get-Acl -Path $homeDir
        $permission = "$username","FullControl","Allow"
        $accessRule = New-Object System.Security.AccessControl.FileSystemAccessRule($permission)
        $acl.AddAccessRule($accessRule)
        Set-Acl -Path $homeDir -AclObject $acl
        Log-Action "Set full control permissions for user '$username' on '$homeDir'."
    }

