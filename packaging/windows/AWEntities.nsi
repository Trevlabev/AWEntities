Unicode true
!include "MUI2.nsh"
Name "AWEntities: IRREGULAR"
OutFile "AWEntities-IRREGULAR-0.116.1-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\GreenKappaLabs\AWEntities"
InstallDirRegKey HKCU "Software\GreenKappaLabs\AWEntities" "InstallDir"
RequestExecutionLevel user
SetCompressor zlib
VIProductVersion "0.116.1.0"
VIAddVersionKey "ProductName" "AWEntities: IRREGULAR"
VIAddVersionKey "CompanyName" "GreenKappa Labs"
VIAddVersionKey "FileDescription" "AWEntities: IRREGULAR Windows installer"
VIAddVersionKey "FileVersion" "0.116.1.0"
VIAddVersionKey "LegalCopyright" "GreenKappa Labs"
!define MUI_ICON "installer.ico"
!define MUI_UNICON "installer.ico"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "AWEntities: IRREGULAR"
!define MUI_WELCOMEPAGE_TEXT "Install AWEntities: IRREGULAR (0.116.1 Alpha / Native Link & Steam Deck). The game runs locally and preserves its saved cases in your Windows user data."
!define MUI_FINISHPAGE_RUN "$INSTDIR\AWEntities.exe"
!define MUI_FINISHPAGE_RUN_NOTCHECKED
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
Section "AWEntities game (required)" SEC_CORE
 SectionIn RO
 SetOutPath "$INSTDIR"
 File "AWEntities.exe"
 File "AWEntities.pck"
 File "GODOT-LICENSE.txt"
 File "GODOT-COPYRIGHT.txt"
 WriteUninstaller "$INSTDIR\Uninstall.exe"
 CreateDirectory "$SMPROGRAMS\GreenKappa Labs"
 CreateShortcut "$SMPROGRAMS\GreenKappa Labs\AWEntities IRREGULAR.lnk" "$INSTDIR\AWEntities.exe"
 WriteRegStr HKCU "Software\GreenKappaLabs\AWEntities" "InstallDir" "$INSTDIR"
 WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GreenKappaLabs.AWEntities" "DisplayName" "AWEntities: IRREGULAR"
 WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GreenKappaLabs.AWEntities" "DisplayVersion" "0.116.1"
 WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GreenKappaLabs.AWEntities" "Publisher" "GreenKappa Labs"
 WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GreenKappaLabs.AWEntities" "DisplayIcon" "$INSTDIR\AWEntities.exe"
 WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GreenKappaLabs.AWEntities" "UninstallString" '"$INSTDIR\Uninstall.exe"'
 WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GreenKappaLabs.AWEntities" "NoModify" 1
 WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GreenKappaLabs.AWEntities" "NoRepair" 1
SectionEnd
Section /o "Desktop shortcut" SEC_DESKTOP
 CreateShortcut "$DESKTOP\AWEntities IRREGULAR.lnk" "$INSTDIR\AWEntities.exe"
SectionEnd
Section "Uninstall"
 Delete "$INSTDIR\AWEntities.exe"
 Delete "$INSTDIR\AWEntities.pck"
 Delete "$INSTDIR\GODOT-LICENSE.txt"
 Delete "$INSTDIR\GODOT-COPYRIGHT.txt"
 Delete "$INSTDIR\Uninstall.exe"
 Delete "$SMPROGRAMS\GreenKappa Labs\AWEntities IRREGULAR.lnk"
 RMDir "$SMPROGRAMS\GreenKappa Labs"
 Delete "$DESKTOP\AWEntities IRREGULAR.lnk"
 DeleteRegKey HKCU "Software\GreenKappaLabs\AWEntities"
 DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GreenKappaLabs.AWEntities"
 RMDir "$INSTDIR"
SectionEnd
