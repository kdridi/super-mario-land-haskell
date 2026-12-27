@echo off
rem Build the game: build\game.gb with its symbols, map and address table.
rem   build.cmd            build
rem   build.cmd verify     build in memory and compare with reference.sha256
rem   build.cmd compare "C:\path\to\released image.gb"
rem   build.cmd check-file build\game.gb     check the file on disk, build no image
rem   build.cmd where 03:6A12
rem This file only finds cabal and GHC and starts the Haskell program "sml"; all the work is in Haskell.
rem Set HEGA_GHC_BIN and HEGA_CABAL_BIN to the folders of ghc.exe and cabal.exe when they are not on PATH.
rem It can be started from any folder: a file given to "compare" or "check-file" is looked up from the folder you are in.
setlocal
if defined HEGA_GHC_BIN set "PATH=%HEGA_GHC_BIN%;%PATH%"
if defined HEGA_CABAL_BIN set "PATH=%HEGA_CABAL_BIN%;%PATH%"
where cabal >nul 2>nul
if errorlevel 1 goto :nocabal
where ghc >nul 2>nul
if errorlevel 1 goto :noghc
if "%~1"=="" goto :default
cabal --project-dir="%~dp0." run -v0 sml -- --root "%~dp0." %*
exit /b %ERRORLEVEL%
:default
cabal --project-dir="%~dp0." run -v0 sml -- --root "%~dp0." build
exit /b %ERRORLEVEL%
:nocabal
echo error: cabal.exe not found. See docs\construire.md.
exit /b 1
:noghc
echo error: ghc.exe not found. See docs\construire.md.
exit /b 1
