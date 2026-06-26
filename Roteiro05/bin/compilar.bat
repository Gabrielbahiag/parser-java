@echo off
setlocal EnableDelayedExpansion
set "SCRIPT_DIR=%~dp0"

echo [1/4] Apagando binarios antigos...
pushd "%SCRIPT_DIR%"
del *.class 2>nul

echo [2/4] Executando o JCup...
call "%SCRIPT_DIR%jcup.bat" "%SCRIPT_DIR%Parser.cup"

echo [3/4] Executando o JFlex...
call "%SCRIPT_DIR%jflex.bat" "%SCRIPT_DIR%Scanner.flex"

echo [4/4] Compilando as classes Java...
set "SOURCE_FILES="
for %%F in (*.java) do set "SOURCE_FILES=!SOURCE_FILES! "%%F""
"%JAVA_HOME%\bin\javac.exe" -cp ".;%SCRIPT_DIR%java-cup-11b-runtime.jar" !SOURCE_FILES!

popd

echo [OK] Processo concluido! Pronto para rodar o Main.
pause