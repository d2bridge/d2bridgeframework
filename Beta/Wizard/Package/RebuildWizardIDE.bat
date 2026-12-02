@echo off
REM Rebuild Lazarus IDE with the updated D2Bridge wizard package.
REM Close Lazarus before running this script.

set LAZBUILD=C:\lazarus\lazbuild.exe
set PCP=C:\laz_conf\Laz44Win64
set LPK=%~dp0d2bridgeframeworkwizard.lpk

echo Building package...
"%LAZBUILD%" --build-all "%LPK%"
if errorlevel 1 goto :fail

echo Building IDE (this may take several minutes)...
"%LAZBUILD%" --primary-config-path="%PCP%" --build-ide=
if errorlevel 1 goto :fail

echo.
echo OK - Restart Lazarus and open New Project wizard.
goto :eof

:fail
echo.
echo FAILED - Close Lazarus completely and run this script again.
exit /b 1
