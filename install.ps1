# Ensure script is running as Administrator
# If (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator"))
# {
#    Write-Error "This script must be run as Administrator"
#    Exit 1
# }
# Function to install Chocolatey if not already installed
function Install-Chocolatey {
    if (-not (Get-Command choco -ErrorAction SilentlyContinue)) {
        Set-ExecutionPolicy Bypass -Scope Process -Force
        [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
        Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
    }
 }
 # Install Chocolatey
 Install-Chocolatey
 # Install NuGet
 choco install nuget.commandline -y
 # Install Java 21.0.3+39
 choco install openjdk -version 21.0.0 -y
 choco install jdk8 -y
 # Install Python
 choco install python -y
 # Install az cli
 choco install python -y
 # Install git
 choco install git -y
 # Install azure powershell
 choco install azurepowershell -y
 # Install .NET Core SDK 8.x
 $dotnetSdkVersion = "8.0"  # Specify the exact version if needed
 choco install dotnet-$dotnetSdkVersion-sdk -y #choco install dotnet-sdk --version $dotnetSdkVersion -y
 # Install PowerShell 7.4
 choco install powershell -y
 # Refresh environment variables to ensure newly installed tools are available
 $env:Path = [System.Environment]::GetEnvironmentVariable("Path", [System.EnvironmentVariableTarget]::Machine)
 [System.Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\Program Files\PowerShell\7", [System.EnvironmentVariableTarget]::Machine)
 [System.Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\Program Files\dotnet", [System.EnvironmentVariableTarget]::Machine)
 $javaPath = "C:\Program Files\OpenJDK\jdk-21"  # Update this to your Java installation path
 # Set JAVA_HOME environment variable
 [System.Environment]::SetEnvironmentVariable("JAVA_HOME", $javaPath, [System.EnvironmentVariableTarget]::Machine)
 # Add Java bin directory to PATH environment variable
 $oldPath = [System.Environment]::GetEnvironmentVariable("Path", [System.EnvironmentVariableTarget]::Machine)
 $newPath = "$javaPath\bin;$oldPath"
 [System.Environment]::SetEnvironmentVariable("Path", $newPath, [System.EnvironmentVariableTarget]::Machine)
 Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force 
 Install-Module sqlserver -AllowClobber -Force
 # Verification of installations
 Write-Host "Verifying installations..."
 $tools = @("nuget", "java", "python", "dotnet", "pwsh", "az-cli", "powershell")
 foreach ($tool in $tools) {
    Write-Host "Verifying $tool installation..."
    $toolPath = Get-Command $tool -ErrorAction SilentlyContinue
    if ($toolPath) {
        Write-Host "$tool is installed at $toolPath"
    } else {
        Write-Host "$tool is not installed"
    }
 }
 # Confirm the changes
 Write-Host "JAVA_HOME is set to: $([System.Environment]::GetEnvironmentVariable("JAVA_HOME", [System.EnvironmentVariableTarget]::Machine))"
 Write-Host "Java bin directory added to PATH."
 Write-Host "Installation complete. Please restart your PowerShell session for changes to take effect."