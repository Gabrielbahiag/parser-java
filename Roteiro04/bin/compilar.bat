@echo off
echo [1/4] Apagando binarios antigos...
del *.class 2>nul

echo [2/4] Executando o JCup...
call jcup Parser.cup

echo [3/4] Executando o JFlex...
call jflex Scanner.flex

echo [4/4] Compilando as classes Java...
"C:\Program Files\Eclipse Adoptium\jdk-17.0.14.7-hotspot\bin\javac.exe" -cp ".;C:\Users\aaath\Downloads\jflex-1.9.1\jflex-1.9.1\bin\java-cup-11b-runtime.jar" *.java

echo [OK] Processo concluido! Pronto para rodar o Main.
pause