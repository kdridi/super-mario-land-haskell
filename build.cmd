@echo off
rem Build the game: build\game.gb with its symbols, map and address table.
rem   build.cmd            build
rem   build.cmd verify     build in memory and compare with reference.sha256
rem   build.cmd compare "C:\path\to\released image.gb"
rem   build.cmd where 03:6A12
rem This file only finds cabal and GHC and starts the Haskell program "sml"; all the work is in Haskell.
rem Set HEGA_GHC_BIN and HEGA_CABAL_BIN to the folders of ghc.exe and cabal.exe when they are not on PATH.
setlocal
if defined HEGA_GHC_BIN set "PATH=%HEGA_GHC_BIN%;%PATH%"
if defined HEGA_CABAL_BIN set "PATH=%HEGA_CABAL_BIN%;%PATH%"
where cabal >nul 2>nul || (echo error: cabal.exe not found. See README.md, "Requirements". & exit /b 1)
where ghc >nul 2>nul || (echo error: ghc.exe not found. See README.md, "Requirements". & exit /b 1)
cd /d "%~dp0"
if "%~1"=="" (
    cabal run -v0 sml -- build
) else (
    cabal run -v0 sml -- %*
)
exit /b %ERRORLEVEL%
