# ===============================================
# |                                             |
# |     WIN10/11 SETUP SCRIPT FOR DEV TOOLS     |
# |        Made by: Hugo Tahara Menegatti       |
# |                                             |
# ===============================================

# ================================================================================================================================
# | Ensure Administrator privileges (Required for Docker, Java, etc.)                                                            |
# | Techs currently installed by the Script: golang, docker, node, python, git, java jdk, vscode                                 |
# | This script also verifies if the techs are already installed in your computer, so it doesn't fail if already has some of the |
# | dependencies installed                                                                                                       |
# |                                                                                                                              |
# | If necessary, add more tools to be installed for your dev environment                                                        |
# ================================================================================================================================

if (-Not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Warning "Please right-click PowerShell and select 'Run as Administrator', then run this script again."
    Pause
    Exit
}

Write-Host "Starting environment setup..." -ForegroundColor Cyan

# Function to check for pre-installed tools and install if missing
function Install-Tool {
    param (
        [string]$Name,
        [string]$WingetId,
        [string]$CommandName
    )

    Write-Host "`nChecking for $Name..." -NoNewline
    
    # Redundancy Check: Does the command already exist in the system PATH?
    if (Get-Command $CommandName -ErrorAction SilentlyContinue) {
        Write-Host " [ALREADY INSTALLED]" -ForegroundColor Green
        Write-Host "    -> Found '$CommandName' on your system. Skipping download." -ForegroundColor DarkGray
    } 
    else {
        Write-Host " [NOT FOUND]" -ForegroundColor Yellow
        Write-Host "    -> Downloading and installing $Name..." -ForegroundColor Cyan
        
        winget install --id $WingetId --exact --accept-package-agreements --accept-source-agreements --silent
        
        # Verify if Winget threw an error
        if ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq 2316632065) { 
            # 2316632065 is Winget's exit code for "already installed" just in case the PATH check missed it
            Write-Host "    [SUCCESS] $Name is ready to go." -ForegroundColor Green
        } else {
            Write-Host "    [ERROR] Winget encountered an issue installing $Name." -ForegroundColor Red
        }
    }
}

# Define the tech stack mapping: Name, Winget ID, and the Command to verify it
$techStack = @(
    [pscustomobject]@{ Name = "Git"; Id = "Git.Git"; Cmd = "git" }
    [pscustomobject]@{ Name = "Node.js"; Id = "OpenJS.NodeJS"; Cmd = "node" }
    [pscustomobject]@{ Name = "Go"; Id = "GoLang.Go"; Cmd = "go" }
    [pscustomobject]@{ Name = "Python 3"; Id = "Python.Python.3.12"; Cmd = "python" }
    [pscustomobject]@{ Name = "Java JDK (Microsoft)"; Id = "Microsoft.OpenJDK.21"; Cmd = "java" }
    [pscustomobject]@{ Name = "Docker Desktop"; Id = "Docker.DockerDesktop"; Cmd = "docker" }
    [pscustomobject]@{ Name = "VS Code"; Id = "Microsoft.VisualStudioCode"; Cmd = "code" }
)

# Iterate through the list and process each tool
foreach ($tech in $techStack) {
    Install-Tool -Name $tech.Name -WingetId $tech.Id -CommandName $tech.Cmd
}

Write-Host "`n=================================================" -ForegroundColor Cyan
Write-Host "Setup script finished!" -ForegroundColor Green
Write-Host "IMPORTANT: You must restart your terminal for the new environment variables to take effect." -ForegroundColor Yellow
Write-Host "Docker Desktop usually requires a full system reboot to finish setting up its backend." -ForegroundColor Yellow
Write-Host "=================================================" -ForegroundColor Cyan