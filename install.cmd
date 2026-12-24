@echo off
rem Copies the skills to %USERPROFILE%\.claude\skills.
for /d %%s in ("%~dp0skills\*") do (
  xcopy /y /i /q "%%s" "%USERPROFILE%\.claude\skills\%%~nxs" >nul && echo installed %%~nxs
)
echo Done. Restart Claude Code.
pause
