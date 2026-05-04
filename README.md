# Automated Developer Environment Setup

This PowerShell script automates the installation of core development tools and dependencies on Windows using Winget (Windows Package Manager). It also includes a redundancy check to detect existing installations.


## Tech Stack Included

By default, the script installs the following technologies:
* **WSL**
* **Git** (`Git.Git`)
* **Node.js** (`OpenJS.NodeJS`)
* **Go** (`GoLang.Go`)
* **Python 3.12** (`Python.Python.3.12`)
* **Java JDK 21** (`Microsoft.OpenJDK.21`)
* **Docker Desktop** (`Docker.DockerDesktop`)
* **Visual Studio Code** (`Microsoft.VisualStudioCode`)

## Prerequisites

* **Windows 10 or Windows 11** (Winget comes pre-installed on modern versions).
* **Administrator Privileges:** Required to install system-wide applications like Docker and Java.

## How to Run

1. Open the Start Menu, type **PowerShell**, right-click it, and select **Run as Administrator**.

2. Navigate to the folder where you saved the script using the `cd` command. For example:
``
cd "C:\Path\To\Your\Script\Folder"
``

3. Temporarily bypass the execution policy to allow the script to run in your current session:
``
   Set-ExecutionPolicy Bypass -Scope Process -Force
``

4. Execute the script:
   ``
   .\smart_setup.ps1
``
5. **Restart your computer** (or at least your terminal) after completion to ensure all new environment variables are fully loaded and Docker's backend is initialized.

## Customization

To add a new tool to the installation list, you need its exact Winget ID. 

1. Search for the tool in PowerShell:
   winget search <app_name>

2. Find the ID (e.g., `Mozilla.Firefox`).
3. Add a new line to the `$techStack` array inside the `.ps1` file, specifying the Name, Winget ID, and the Command used to verify it in the terminal:
``
   [pscustomobject]@{ Name = "Firefox"; Id = "Mozilla.Firefox"; Cmd = "firefox" }
``