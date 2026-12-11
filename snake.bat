@echo off
setlocal EnableDelayedExpansion
title SA@echo off
setlocal EnableDelayedExpansion
title SNAKE
mode con: cols=46 lines=27
color 0E

:: --- NASTAVENI HERNI PLOCHY, RYCHLOSTI A ZNAKU ---
set "SIRKA=30"
set "VYSKA=15"
set "RYCHLOST_MS=150"
set "ZNAK_JIDLA=*"
set "ZNAK_BONUS=$"
set "BONUS_CAS_SEK=7"
set "NEJ_SKORE=0"

:: ==========================================
:: START / RESTART NOVE HRY
:: ==========================================
:NovaHra
color 0E
set "DELKA=3"
set "SMER=D"
set "SKORE=0"
set "BX=0"
set "BY=0"
set "BONUS_AKTIVNI=0"
set "BONUS_KONEC_SEK=0"

:: Pocatecni souradnice (1 = hlava)
set "X1=10"
set "Y1=7"
set "X2=9"
set "Y2=7"
set "X3=8"
set "Y3=7"

call :NoveJidlo

:: ==========================================
:: HLAVNI HERNI SMYCKA
:: ==========================================
:Smycka
:: Zjisteni aktualniho casu v sekundach od pulnoci (a vyprseni bonusu)
for /f "delims=" %%t in ('powershell -noprofile -command "[int][DateTime]::Now.TimeOfDay.TotalSeconds"') do set "NYNI_SEK=%%t"

set "BON_TEXT=---"
if "!BONUS_AKTIVNI!"=="1" (
    set /a "ZBYVA_SEK=BONUS_KONEC_SEK - NYNI_SEK"
    if !ZBYVA_SEK! LEQ 0 (
        set "BONUS_AKTIVNI=0"
        set "BX=0"
        set "BY=0"
        set "BONUS_KONEC_SEK=0"
    ) else (
        set "BON_TEXT=!ZBYVA_SEK!s "
    )
)

cls
echo  SK:!SKORE! ^| REC:!NEJ_SKORE! ^| BON:!BON_TEXT!^| WASD
echo  ==========================================

:: Vykresleni herni plochy
for /L %%y in (1,1,!VYSKA!) do (
    set "RADEK= #"
    for /L %%x in (1,1,!SIRKA!) do (
        set "ZNAK= "
        
        if "%%x"=="!JX!" if "%%y"=="!JY!" set "ZNAK=!ZNAK_JIDLA!"
        if "!BONUS_AKTIVNI!"=="1" if "%%x"=="!BX!" if "%%y"=="!BY!" set "ZNAK=!ZNAK_BONUS!"
        
        for /L %%i in (2,1,!DELKA!) do (
            if "%%x"=="!X%%i!" if "%%y"=="!Y%%i!" set "ZNAK=o"
        )
        
        if "%%x"=="!X1!" if "%%y"=="!Y1!" set "ZNAK=O"
        
        set "RADEK=!RADEK!!ZNAK!"
    )
    echo !RADEK!#
)
echo  ==========================================

:: --- KONSTANTNI CEKANI A CTENI KLAVESY BEZ ZRYCHLENI ---
for /f "delims=" %%k in ('powershell -noprofile -command "$sw=[Diagnostics.Stopwatch]::StartNew(); $k=''; while($sw.ElapsedMilliseconds -lt %RYCHLOST_MS%){ if([Console]::KeyAvailable){ $key=[Console]::ReadKey($true).Key; if($key -in 'W','UpArrow'){$k='W'} elseif($key -in 'S','DownArrow'){$k='S'} elseif($key -in 'A','LeftArrow'){$k='A'} elseif($key -in 'D','RightArrow'){$k='D'} } Start-Sleep -Milliseconds 10 }; Write-Output $k"') do set "NOVY_SMER=%%k"

if "!NOVY_SMER!"=="W" if not "!SMER!"=="S" set "SMER=W"
if "!NOVY_SMER!"=="S" if not "!SMER!"=="W" set "SMER=S"
if "!NOVY_SMER!"=="A" if not "!SMER!"=="D" set "SMER=A"
if "!NOVY_SMER!"=="D" if not "!SMER!"=="A" set "SMER=D"

:: --- POSUN TELA HADA ---
set "STARY_OCAS_X=!X%DELKA%!"
set "STARY_OCAS_Y=!Y%DELKA%!"

for /L %%i in (!DELKA!,-1,2) do (
    set /a "PRED=%%i-1"
    for %%p in (!PRED!) do (
        set "X%%i=!X%%p!"
        set "Y%%i=!Y%%p!"
    )
)

:: --- POSUN HLAVY HADA ---
if "!SMER!"=="W" set /a "Y1-=1"
if "!SMER!"=="S" set /a "Y1+=1"
if "!SMER!"=="A" set /a "X1-=1"
if "!SMER!"=="D" set /a "X1+=1"

:: --- KOLIZE SE STENOU ---
if !X1! LSS 1 goto :KonecHry
if !X1! GTR !SIRKA! goto :KonecHry
if !Y1! LSS 1 goto :KonecHry
if !Y1! GTR !VYSKA! goto :KonecHry

:: --- KOLIZE SE SEBOU SAMYM ---
for /L %%i in (2,1,!DELKA!) do (
    if "!X1!"=="!X%%i!" if "!Y1!"=="!Y%%i!" goto :KonecHry
)

:: --- SNEDENI JIDLA ---
if "!X1!"=="!JX!" if "!Y1!"=="!JY!" (
    set /a "DELKA+=1"
    set /a "SKORE+=10"
    set "X!DELKA!=!STARY_OCAS_X!"
    set "Y!DELKA!=!STARY_OCAS_Y!"
    call :NoveJidlo
)

:: --- KONTROLA / SPAWN BONUSOVE ODMENY ---
if "!BONUS_AKTIVNI!"=="1" (
    if "!X1!"=="!BX!" if "!Y1!"=="!BY!" (
        set /a "DELKA+=1"
        set /a "SKORE+=20"
        set "X!DELKA!=!STARY_OCAS_X!"
        set "Y!DELKA!=!STARY_OCAS_Y!"
        set "BONUS_AKTIVNI=0"
        set "BX=0"
        set "BY=0"
        set "BONUS_KONEC_SEK=0"
    ) else (
        for /f "delims=" %%t in ('powershell -noprofile -command "[int][DateTime]::Now.TimeOfDay.TotalSeconds"') do set "TED_SEK=%%t"
        if !TED_SEK! GEQ !BONUS_KONEC_SEK! (
            set "BONUS_AKTIVNI=0"
            set "BX=0"
            set "BY=0"
            set "BONUS_KONEC_SEK=0"
        )
    )
) else (
    set /a "SANCA=!RANDOM! %% 100"
    if !SANCA! LSS 12 call :NovyBonus
)

goto :Smycka

:: ==========================================
:: PODPROGRAMY
:: ==========================================
:NoveJidlo
set /a "JX=(!RANDOM! %% !SIRKA!) + 1"
set /a "JY=(!RANDOM! %% !VYSKA!) + 1"
for /L %%i in (1,1,!DELKA!) do (
    if "!JX!"=="!X%%i!" if "!JY!"=="!Y%%i!" goto :NoveJidlo
)
if "!BONUS_AKTIVNI!"=="1" if "!JX!"=="!BX!" if "!JY!"=="!BY!" goto :NoveJidlo
exit /b

:NovyBonus
set /a "BX=(!RANDOM! %% !SIRKA!) + 1"
set /a "BY=(!RANDOM! %% !VYSKA!) + 1"
for /L %%i in (1,1,!DELKA!) do (
    if "!BX!"=="!X%%i!" if "!BY!"=="!Y%%i!" goto :NovyBonus
)
if "!BX!"=="!JX!" if "!BY!"=="!JY!" goto :NovyBonus
for /f "delims=" %%t in ('powershell -noprofile -command "[int][DateTime]::Now.TimeOfDay.TotalSeconds"') do set "START_SEK=%%t"
set /a "BONUS_KONEC_SEK=START_SEK + BONUS_CAS_SEK"
set "BONUS_AKTIVNI=1"
exit /b

:KonecHry
if !SKORE! GTR !NEJ_SKORE! set "NEJ_SKORE=!SKORE!"
cls
color 06
echo.
echo   ========================================
echo                  KONEC HRY!
echo   ========================================
echo.
echo         Tvoje skore:    !SKORE!
echo         Nejvyssi skore: !NEJ_SKORE!
echo.
echo   ========================================
choice /c AN /n /m "   Chces novou hru? [A/N]: "
if errorlevel 2 goto :CustomKonec
if errorlevel 1 goto :NovaHra

:CustomKonec
cls
color 0E
echo.
echo.
echo    ######################################
echo    #                                    #
echo    #      DIKY ZA DOHRANI HADA!         #
echo    #                                    #
echo    #   TVUJ CELKOVY REKORD: !NEJ_SKORE!
echo    #                                    #
echo    ######################################
echo.
echo.
timeout /t 3 /nobreak >nul
exit
mode con: cols=46 lines=27
color 0E

:: --- NASTAVENI HERNI PLOCHY, RYCHLOSTI A ZNAKU ---
set "SIRKA=30"
set "VYSKA=15"
set "RYCHLOST_MS=150"
set "ZNAK_JIDLA=*"
set "ZNAK_BONUS=$"
set "BONUS_CAS_SEK=7"
set "NEJ_SKORE=0"

:: ==========================================
:: START / RESTART NOVE HRY
:: ==========================================
:NovaHra
color 0E
set "DELKA=3"
set "SMER=D"
set "SKORE=0"
set "BX=0"
set "BY=0"
set "BONUS_AKTIVNI=0"
set "BONUS_KONEC_SEK=0"

:: Pocatecni souradnice (1 = hlava)
set "X1=10"
set "Y1=7"
set "X2=9"
set "Y2=7"
set "X3=8"
set "Y3=7"

call :NoveJidlo

:: ==========================================
:: HLAVNI HERNI SMYCKA
:: ==========================================
:Smycka
:: Zjisteni aktualniho casu v sekundach od pulnoci (a vyprseni bonusu)
for /f "delims=" %%t in ('powershell -noprofile -command "[int][DateTime]::Now.TimeOfDay.TotalSeconds"') do set "NYNI_SEK=%%t"

set "BON_TEXT=---"
if "!BONUS_AKTIVNI!"=="1" (
    set /a "ZBYVA_SEK=BONUS_KONEC_SEK - NYNI_SEK"
    if !ZBYVA_SEK! LEQ 0 (
        set "BONUS_AKTIVNI=0"
        set "BX=0"
        set "BY=0"
        set "BONUS_KONEC_SEK=0"
    ) else (
        set "BON_TEXT=!ZBYVA_SEK!s "
    )
)

cls
echo  SK:!SKORE! ^| REC:!NEJ_SKORE! ^| BON:!BON_TEXT!^| WASD
echo  ==========================================

:: Vykresleni herni plochy
for /L %%y in (1,1,!VYSKA!) do (
    set "RADEK= #"
    for /L %%x in (1,1,!SIRKA!) do (
        set "ZNAK= "
        
        if "%%x"=="!JX!" if "%%y"=="!JY!" set "ZNAK=!ZNAK_JIDLA!"
        if "!BONUS_AKTIVNI!"=="1" if "%%x"=="!BX!" if "%%y"=="!BY!" set "ZNAK=!ZNAK_BONUS!"
        
        for /L %%i in (2,1,!DELKA!) do (
            if "%%x"=="!X%%i!" if "%%y"=="!Y%%i!" set "ZNAK=o"
        )
        
        if "%%x"=="!X1!" if "%%y"=="!Y1!" set "ZNAK=O"
        
        set "RADEK=!RADEK!!ZNAK!"
    )
    echo !RADEK!#
)
echo  ==========================================


for /f "delims=" %%k in ('powershell -noprofile -command "$sw=[Diagnostics.Stopwatch]::StartNew(); $k=''; while($sw.ElapsedMilliseconds -lt %RYCHLOST_MS%){ if([Console]::KeyAvailable){ $key=[Console]::ReadKey($true).Key; if($key -in 'W','UpArrow'){$k='W'} elseif($key -in 'S','DownArrow'){$k='S'} elseif($key -in 'A','LeftArrow'){$k='A'} elseif($key -in 'D','RightArrow'){$k='D'} } Start-Sleep -Milliseconds 10 }; Write-Output $k"') do set "NOVY_SMER=%%k"

if "!NOVY_SMER!"=="W" if not "!SMER!"=="S" set "SMER=W"
if "!NOVY_SMER!"=="S" if not "!SMER!"=="W" set "SMER=S"
if "!NOVY_SMER!"=="A" if not "!SMER!"=="D" set "SMER=A"
if "!NOVY_SMER!"=="D" if not "!SMER!"=="A" set "SMER=D"

:: --- POSUN TELA HADA ---
set "STARY_OCAS_X=!X%DELKA%!"
set "STARY_OCAS_Y=!Y%DELKA%!"

for /L %%i in (!DELKA!,-1,2) do (
    set /a "PRED=%%i-1"
    for %%p in (!PRED!) do (
        set "X%%i=!X%%p!"
        set "Y%%i=!Y%%p!"
    )
)

:: --- POSUN HLAVY HADA ---
if "!SMER!"=="W" set /a "Y1-=1"
if "!SMER!"=="S" set /a "Y1+=1"
if "!SMER!"=="A" set /a "X1-=1"
if "!SMER!"=="D" set /a "X1+=1"

:: --- KOLIZE SE STENOU ---
if !X1! LSS 1 goto :KonecHry
if !X1! GTR !SIRKA! goto :KonecHry
if !Y1! LSS 1 goto :KonecHry
if !Y1! GTR !VYSKA! goto :KonecHry

:: --- KOLIZE SE SEBOU SAMYM ---
for /L %%i in (2,1,!DELKA!) do (
    if "!X1!"=="!X%%i!" if "!Y1!"=="!Y%%i!" goto :KonecHry
)

:: --- SNEDENI JIDLA ---
if "!X1!"=="!JX!" if "!Y1!"=="!JY!" (
    set /a "DELKA+=1"
    set /a "SKORE+=10"
    set "X!DELKA!=!STARY_OCAS_X!"
    set "Y!DELKA!=!STARY_OCAS_Y!"
    call :NoveJidlo
)

:: --- KONTROLA / SPAWN BONUSOVE ODMENY ---
if "!BONUS_AKTIVNI!"=="1" (
    if "!X1!"=="!BX!" if "!Y1!"=="!BY!" (
        set /a "DELKA+=1"
        set /a "SKORE+=20"
        set "X!DELKA!=!STARY_OCAS_X!"
        set "Y!DELKA!=!STARY_OCAS_Y!"
        set "BONUS_AKTIVNI=0"
        set "BX=0"
        set "BY=0"
        set "BONUS_KONEC_SEK=0"
    ) else (
        for /f "delims=" %%t in ('powershell -noprofile -command "[int][DateTime]::Now.TimeOfDay.TotalSeconds"') do set "TED_SEK=%%t"
        if !TED_SEK! GEQ !BONUS_KONEC_SEK! (
            set "BONUS_AKTIVNI=0"
            set "BX=0"
            set "BY=0"
            set "BONUS_KONEC_SEK=0"
        )
    )
) else (
    set /a "SANCA=!RANDOM! %% 100"
    if !SANCA! LSS 12 call :NovyBonus
)

goto :Smycka

:: ==========================================
:: PODPROGRAMY
:: ==========================================
:NoveJidlo
set /a "JX=(!RANDOM! %% !SIRKA!) + 1"
set /a "JY=(!RANDOM! %% !VYSKA!) + 1"
for /L %%i in (1,1,!DELKA!) do (
    if "!JX!"=="!X%%i!" if "!JY!"=="!Y%%i!" goto :NoveJidlo
)
if "!BONUS_AKTIVNI!"=="1" if "!JX!"=="!BX!" if "!JY!"=="!BY!" goto :NoveJidlo
exit /b

:NovyBonus
set /a "BX=(!RANDOM! %% !SIRKA!) + 1"
set /a "BY=(!RANDOM! %% !VYSKA!) + 1"
for /L %%i in (1,1,!DELKA!) do (
    if "!BX!"=="!X%%i!" if "!BY!"=="!Y%%i!" goto :NovyBonus
)
if "!BX!"=="!JX!" if "!BY!"=="!JY!" goto :NovyBonus
for /f "delims=" %%t in ('powershell -noprofile -command "[int][DateTime]::Now.TimeOfDay.TotalSeconds"') do set "START_SEK=%%t"
set /a "BONUS_KONEC_SEK=START_SEK + BONUS_CAS_SEK"
set "BONUS_AKTIVNI=1"
exit /b

:KonecHry
if !SKORE! GTR !NEJ_SKORE! set "NEJ_SKORE=!SKORE!"
cls
color 06
echo.
echo   ========================================
echo                  KONEC HRY!
echo   ========================================
echo.
echo         Tvoje skore:    !SKORE!
echo         Nejvyssi skore: !NEJ_SKORE!
echo.
echo   ========================================
choice /c AN /n /m "   Chces novou hru? [A/N]: "
if errorlevel 2 goto :CustomKonec
if errorlevel 1 goto :NovaHra

:CustomKonec
cls
color 0E
echo.
echo.
echo    ######################################
echo 
echo    #                                    
echo    #      DIKY ZA DOHRANI HADA!         
echo    #                                   
echo    #   TVUJ CELKOVY REKORD: !NEJ_SKORE! 
echo    #                                    
echo    ######################################
echo.
echo.
timeout /t 3 /nobreak >nul
exit