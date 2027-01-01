@echo off
rem Downloads the Windows App Runtime redistributable, verifies its Microsoft
rem Authenticode signature, and only then runs the installer silently.
rem
rem The aka.ms URL may serve updated builds, so a fixed file hash would become
rem stale. Instead, require Windows to validate the Authenticode signature
rem chain and require the signing certificate's simple name to be Microsoft
rem Corporation before executing the downloaded file.

setlocal

set "URL=https://aka.ms/windowsappsdk/2.5/2.5.1/windowsappruntimeinstall-x64.exe"
set "OUT=%TEMP%\WindowsAppRuntimeInstall-x64.exe"

curl.exe -fsSL -o "%OUT%" "%URL%"
if errorlevel 1 (
    echo Failed to download Windows App Runtime 2.5 from %URL% 1>&2
    del /f /q "%OUT%" >nul 2>&1
    exit /b 1
)

powershell.exe -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command "$ErrorActionPreference = 'Stop'; $signature = Get-AuthenticodeSignature -LiteralPath '%OUT%'; if ($signature.Status -ne 'Valid') { Write-Error ('Windows App Runtime signature validation failed: ' + $signature.Status); exit 1 }; if ($null -eq $signature.SignerCertificate -or $signature.SignerCertificate.GetNameInfo([System.Security.Cryptography.X509Certificates.X509NameType]::SimpleName, $false) -ne 'Microsoft Corporation') { Write-Error 'Downloaded installer is not signed by Microsoft Corporation.'; exit 1 }; & '%OUT%' --quiet; exit $LASTEXITCODE"
set "EXITCODE=%ERRORLEVEL%"

del /f /q "%OUT%" >nul 2>&1

exit /b %EXITCODE%
