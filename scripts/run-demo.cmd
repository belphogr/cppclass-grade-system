@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0.." || exit /b 1

set "SOURCE=."
set "BUILD=build-run-console"
set "TARGET=grade_cli"
if /i "%~1"=="console" goto find_tools
if /i not "%~1"=="qt" goto failed
set "SOURCE=qt-gui"
set "BUILD=build-run-qt"
set "TARGET=grade_gui"

:find_tools
set "QT_KIT="
set "QT_TOOLS="
if defined Qt6_ROOT call :try_qt "%Qt6_ROOT%"
for %%R in ("%SystemDrive%\Qt" "D:\Qt" "E:\Qt" "%LOCALAPPDATA%\Qt" "%USERPROFILE%\Qt") do call :find_qt "%%~R"

if /i "%TARGET%"=="grade_gui" if not defined QT_KIT (
    echo Qt 6 Widgets SDK not found. Set Qt6_ROOT to the Qt MinGW kit folder.
    goto failed
)
if defined QT_KIT for %%D in ("%QT_KIT%\..\..") do set "QT_TOOLS=%%~fD\Tools"

set "CXX="
if defined GRADE_MINGW_BIN call :try_cxx "%GRADE_MINGW_BIN%\g++.exe"
set "QT_GCC="
if defined QT_KIT for /f "tokens=3" %%V in ('findstr /b /c:"QT_GCC_MAJOR_VERSION =" "%QT_KIT%\mkspecs\qconfig.pri" 2^>nul') do set "QT_GCC=%%V"
if defined QT_GCC for /d %%D in ("%QT_TOOLS%\mingw%QT_GCC%*_64") do call :try_cxx "%%~D\bin\g++.exe"
if defined QT_TOOLS for /d %%D in ("%QT_TOOLS%\mingw*_64") do call :try_cxx "%%~D\bin\g++.exe"
for /f "delims=" %%F in ('where g++.exe 2^>nul') do call :try_cxx "%%F"
if not defined CXX (
    echo MinGW g++ not found. Install MinGW or set GRADE_MINGW_BIN to its bin folder.
    goto failed
)
for %%F in ("%CXX%") do set "PATH=%%~dpF;%PATH%"
if defined QT_KIT set "PATH=%QT_KIT%\bin;%PATH%"

set "CMAKE_EXE="
if defined QT_TOOLS call :try_cmake "%QT_TOOLS%\CMake_64\bin\cmake.exe"
for /f "delims=" %%F in ('where cmake.exe 2^>nul') do call :try_cmake "%%F"
call :try_cmake "%ProgramFiles%\CMake\bin\cmake.exe"
if not defined CMAKE_EXE (
    echo CMake not found. Install CMake and add its bin folder to PATH.
    goto failed
)

set "GENERATOR=Ninja"
set "BUILD_TOOL="
if defined QT_TOOLS call :try_build_tool "%QT_TOOLS%\Ninja\ninja.exe"
for %%F in ("%CMAKE_EXE%") do call :try_build_tool "%%~dpFninja.exe"
for /f "delims=" %%F in ('where ninja.exe 2^>nul') do call :try_build_tool "%%F"
if not defined BUILD_TOOL (
    set "GENERATOR=MinGW Makefiles"
    for /f "delims=" %%F in ('where mingw32-make.exe 2^>nul') do call :try_build_tool "%%F"
)
if not defined BUILD_TOOL (
    echo Ninja or mingw32-make is required to build.
    goto failed
)

echo Building %TARGET%...
if /i "%TARGET%"=="grade_gui" (
    "%CMAKE_EXE%" -S "%SOURCE%" -B "%BUILD%" -G "%GENERATOR%" "-DCMAKE_BUILD_TYPE=Release" "-DCMAKE_CXX_COMPILER=%CXX%" "-DCMAKE_MAKE_PROGRAM=%BUILD_TOOL%" "-DQt6_ROOT=%QT_KIT%"
) else (
    "%CMAKE_EXE%" -S "%SOURCE%" -B "%BUILD%" -G "%GENERATOR%" "-DCMAKE_BUILD_TYPE=Release" "-DCMAKE_CXX_COMPILER=%CXX%" "-DCMAKE_MAKE_PROGRAM=%BUILD_TOOL%"
)
if errorlevel 1 goto failed
"%CMAKE_EXE%" --build "%BUILD%" --target "%TARGET%"
if errorlevel 1 goto failed

if /i "%TARGET%"=="grade_gui" (
    start "" "%BUILD%\%TARGET%.exe"
    if errorlevel 1 goto failed
) else (
    "%BUILD%\%TARGET%.exe"
    if errorlevel 1 goto failed
)
popd
exit /b 0

:failed
echo.
echo Build or launch failed. Check the output above.
pause
popd
exit /b 1

:find_qt
if defined QT_KIT exit /b
for /d %%V in ("%~1\6.*") do call :try_qt "%%~fV\mingw_64"
exit /b

:try_qt
if defined QT_KIT exit /b
if not exist "%~1\lib\cmake\Qt6Widgets\Qt6WidgetsConfig.cmake" exit /b
if not exist "%~1\bin\Qt6Widgets.dll" exit /b
if not exist "%~1\lib\libQt6Widgets.a" if not exist "%~1\lib\libQt6Widgets.dll.a" exit /b
set "QT_KIT=%~f1"
exit /b

:try_cxx
if not defined CXX if exist "%~1" set "CXX=%~f1"
exit /b

:try_cmake
if defined CMAKE_EXE exit /b
if not exist "%~1" exit /b
"%~1" --version >nul 2>&1
if not errorlevel 1 set "CMAKE_EXE=%~f1"
exit /b

:try_build_tool
if not defined BUILD_TOOL if exist "%~1" set "BUILD_TOOL=%~f1"
exit /b
