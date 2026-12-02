; Stereo3D Studio - Windows setup wizard (NSIS 3, Modern UI 2)
;
; Build (Windows or Linux):  makensis -DVERSION=1.4 -DSRC=<staged package folder> installer/Stereo3DStudio.nsi
; The staged folder is the release package WITHOUT a models folder. The wizard copies the app, then runs
; installer\install.ps1 unattended and shows its output live.
;   Update         replaces the program files only - models, settings, Python and PyTorch stay (rebuilt only if broken)
;   Fresh install  sets up Python + PyTorch again, and offers to move models over from older Stereo3D Studio folders
; The models folder is always kept - by Update, Fresh install and Uninstall (unless you say otherwise there).

Unicode true
!ifndef VERSION
  !define VERSION "1.4.2"
!endif
!ifndef SRC
  !define SRC ".."
!endif
!define APP "Stereo3D Studio"
!define EXE "Stereo3DStudio.exe"
!define UNINST_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\Stereo3DStudio"
!define APP_KEY "Software\Stereo3D Studio"

Name "${APP} ${VERSION}"
OutFile "Stereo3DStudio_v${VERSION}_Setup.exe"
; per-user install: no admin rights, and the app can write its models folder next to itself
RequestExecutionLevel user
InstallDir "C:\Apps\Stereo3DStudio"
InstallDirRegKey HKCU "${APP_KEY}" "InstallDir"
SetCompressor /SOLID lzma
ShowInstDetails show
ShowUninstDetails show
BrandingText "${APP} ${VERSION} — by Drew Medina"

!ifndef VIVERSION
  !define VIVERSION "${VERSION}.0.0"   ; Windows wants four numbers: pass -DVIVERSION=1.4.1.0 for three-part versions
!endif
VIProductVersion "${VIVERSION}"
VIAddVersionKey "ProductName" "${APP}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "FileDescription" "${APP} setup"
VIAddVersionKey "CompanyName" "Drew Medina"
VIAddVersionKey "LegalCopyright" "Copyright (C) 2026 Drew Medina"

!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "FileFunc.nsh"
!include "x64.nsh"
!include "nsDialogs.nsh"

!define MUI_ICON "${SRC}\assets\stereo3dstudio.ico"
!define MUI_UNICON "${SRC}\assets\stereo3dstudio.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP "${SRC}\installer\wizard_side.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "${SRC}\installer\wizard_side.bmp"
!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_RIGHT
!define MUI_HEADERIMAGE_BITMAP "${SRC}\installer\wizard_header.bmp"
!define MUI_HEADERIMAGE_BITMAP_STRETCH AspectFitHeight
!define MUI_ABORTWARNING
!define MUI_COMPONENTSPAGE_SMALLDESC

!define MUI_WELCOMEPAGE_TITLE "Welcome to ${APP} ${VERSION}"
!define MUI_WELCOMEPAGE_TEXT "${APP} turns 2D videos and pictures into 3D for the Samsung Odyssey 3D, 3D TVs and VR headsets, and makes depth maps.$\r$\n$\r$\nNext you choose:$\r$\n$\r$\n  - Update: replaces the program files only. Your models, settings, Python and PyTorch stay. Quick.$\r$\n  - Fresh install: sets everything up again (about 3 GB, usually 5 to 20 minutes). Your models folder is still kept.$\r$\n$\r$\nPlease close ${APP} before you continue."
!insertmacro MUI_PAGE_WELCOME
!define MUI_LICENSEPAGE_TEXT_TOP "${APP} is free for personal and other non-commercial use, and may not be sold."
!insertmacro MUI_PAGE_LICENSE "${SRC}\LICENSE"
Page custom ModePage ModePageLeave
!define MUI_PAGE_CUSTOMFUNCTION_PRE SkipIfUpdate
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\${EXE}"
!define MUI_FINISHPAGE_RUN_TEXT "Start ${APP}"
!define MUI_FINISHPAGE_LINK "Stereo3D Studio on GitHub"
!define MUI_FINISHPAGE_LINK_LOCATION "https://github.com/drewmedina55-ux/Stereo3DStudio"
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"

Var SetupFailed
Var Mode          ; "update" or "fresh"
Var Existing      ; folder of an existing install ("" if none)
Var Dlg
Var RbUpdate
Var RbFresh

; ------------------------------------------------------------------------------------------------ install or update
Function ModePage
  !insertmacro MUI_HEADER_TEXT "Install or update" "Choose how to set up ${APP} ${VERSION}."
  nsDialogs::Create 1018
  Pop $Dlg
  ${If} $Existing != ""
    ${NSD_CreateLabel} 0 0 100% 28u "${APP} is already installed in:$\r$\n$Existing"
  ${Else}
    ${NSD_CreateLabel} 0 0 100% 28u "No ${APP} install was found. Choose Fresh install (or Update and point it at an existing ${APP} folder)."
  ${EndIf}
  Pop $0
  ${NSD_CreateRadioButton} 0 36u 100% 12u "&Update (recommended when ${APP} is installed)"
  Pop $RbUpdate
  ${NSD_CreateLabel} 12u 50u 95% 26u "Replaces the program files only. Keeps your models, settings, Python and PyTorch (they are set up again only if they are missing or broken). Quick."
  Pop $0
  ${NSD_CreateRadioButton} 0 82u 100% 12u "&Fresh install"
  Pop $RbFresh
  ${NSD_CreateLabel} 12u 96u 95% 34u "Sets up Python and PyTorch for your GPU again (about 3 GB). The models folder in the target folder is kept, and you can bring models over from older ${APP} folders."
  Pop $0
  ${If} $Mode == "update"
    ${NSD_Check} $RbUpdate
  ${Else}
    ${NSD_Check} $RbFresh
  ${EndIf}
  nsDialogs::Show
FunctionEnd

Function ModePageLeave
  ${NSD_GetState} $RbUpdate $0
  ${If} $0 == ${BST_CHECKED}
    StrCpy $Mode "update"
  ${Else}
    StrCpy $Mode "fresh"
  ${EndIf}
FunctionEnd

Function SkipIfUpdate
  ${If} $Mode == "update"
    Abort          ; Update keeps the current components and shortcuts
  ${EndIf}
FunctionEnd

; ------------------------------------------------------------------------------------------------ install
Section "${APP} (required)" SecApp
  SectionIn RO
  SetShellVarContext current
  StrCpy $SetupFailed "0"

  ${If} $Mode == "update"
    DetailPrint "Update: keeping models, settings, Python and PyTorch."
  ${Else}
    DetailPrint "Fresh install: keeping the models folder."
  ${EndIf}
  ; refresh the program code so no outdated files linger — never the models folder
  RMDir /r "$INSTDIR\app"
  RMDir /r "$INSTDIR\engine"
  RMDir /r "$INSTDIR\thirdparty"

  SetOutPath "$INSTDIR"
  File /r "${SRC}\*.*"
  CreateDirectory "$INSTDIR\models"

  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "${APP_KEY}" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "${UNINST_KEY}" "DisplayName" "${APP}"
  WriteRegStr HKCU "${UNINST_KEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNINST_KEY}" "Publisher" "Drew Medina"
  WriteRegStr HKCU "${UNINST_KEY}" "URLInfoAbout" "https://github.com/drewmedina55-ux/Stereo3DStudio"
  WriteRegStr HKCU "${UNINST_KEY}" "DisplayIcon" "$INSTDIR\${EXE}"
  WriteRegStr HKCU "${UNINST_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINST_KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegDWORD HKCU "${UNINST_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINST_KEY}" "NoRepair" 1
  WriteRegDWORD HKCU "${UNINST_KEY}" "EstimatedSize" 7000000

  CreateShortCut "$SMPROGRAMS\${APP}.lnk" "$INSTDIR\${EXE}" "" "$INSTDIR\${EXE}" 0 SW_SHOWNORMAL "" "2D to 3D converter"
SectionEnd

Section "Desktop shortcut" SecDesktop
  SetShellVarContext current
  ${If} $Mode == "update"
  ${AndIfNot} ${FileExists} "$DESKTOP\${APP}.lnk"
    Return         ; Update doesn't bring back a desktop shortcut you removed
  ${EndIf}
  CreateShortCut "$DESKTOP\${APP}.lnk" "$INSTDIR\${EXE}" "" "$INSTDIR\${EXE}" 0 SW_SHOWNORMAL "" "2D to 3D converter"
SectionEnd

Section "Depth Anything V2 Large (1.3 GB)" SecLarge
  ; nothing here: the setup step below downloads it when this is ticked
SectionEnd

Section "-Runtime setup" SecRuntime
  ; Python + PyTorch + packages for this PC's GPU. install.ps1 never touches the models folder.
  StrCpy $0 "no"
  ${If} ${SectionIsSelected} ${SecLarge}
    StrCpy $0 "yes"
  ${EndIf}
  StrCpy $1 "$WINDIR\Sysnative\WindowsPowerShell\v1.0\powershell.exe"   ; 64-bit PowerShell
  ${IfNot} ${FileExists} "$1"
    StrCpy $1 "$SYSDIR\WindowsPowerShell\v1.0\powershell.exe"
  ${EndIf}
  SetDetailsPrint both
  ${If} $Mode == "update"
    StrCpy $3 "-Update"
    StrCpy $0 "no"
    DetailPrint "Updating the 3D engine packages (Python and PyTorch are kept unless they need repair)…"
  ${Else}
    StrCpy $3 ""
    DetailPrint "Looking for models in older ${APP} folders…"
    nsExec::ExecToLog '"$1" -NoProfile -ExecutionPolicy Bypass -File "$INSTDIR\installer\move_models.ps1" -Target "$INSTDIR"'
    Pop $2
    DetailPrint "Setting up Python, PyTorch and the 3D engine for your GPU (5–20 minutes)…"
  ${EndIf}
  DetailPrint "Details are also saved to $INSTDIR\install_log.txt"
  nsExec::ExecToLog '"$1" -NoProfile -ExecutionPolicy Bypass -File "$INSTDIR\installer\install.ps1" -Unattended -NoShortcuts -LargeModel $0 $3'
  Pop $2
  ${If} $2 != "0"
    StrCpy $SetupFailed "1"
    DetailPrint "Setup step failed (code $2)."
    MessageBox MB_ICONEXCLAMATION|MB_OK "${APP} was copied, but setting up Python/PyTorch did not finish (code $2).$\r$\n$\r$\nCheck your internet connection and NVIDIA driver, then run Setup again — it repairs the install. If it keeps failing, send install_log.txt from the install folder."
  ${Else}
    DetailPrint "${APP} ${VERSION} is installed."
  ${EndIf}
SectionEnd

!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SecApp} "The app, the 3D engine and its GPU runtime (downloaded for your graphics card during setup)."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecDesktop} "Put a ${APP} shortcut on the desktop."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecLarge} "The default depth model. Licensed CC BY-NC 4.0: personal / non-commercial use only. Untick to download it later from the Models window."
!insertmacro MUI_FUNCTION_DESCRIPTION_END

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP|MB_OK "${APP} needs 64-bit Windows 10 or 11."
    Abort
  ${EndIf}
  ; find an existing install (Windows Settings > Apps entry) and offer to update it
  StrCpy $Existing ""
  ReadRegStr $0 HKCU "${UNINST_KEY}" "InstallLocation"
  ${If} $0 != ""
  ${AndIf} ${FileExists} "$0\${EXE}"
    StrCpy $Existing $0
    StrCpy $INSTDIR $0
  ${ElseIf} ${FileExists} "$INSTDIR\${EXE}"
    StrCpy $Existing $INSTDIR
  ${EndIf}
  ${If} $Existing != ""
    StrCpy $Mode "update"
  ${Else}
    StrCpy $Mode "fresh"
  ${EndIf}
FunctionEnd

; ------------------------------------------------------------------------------------------------ uninstall
Section "Uninstall"
  SetShellVarContext current
  Delete "$DESKTOP\${APP}.lnk"
  Delete "$SMPROGRAMS\${APP}.lnk"

  RMDir /r "$INSTDIR\app"
  RMDir /r "$INSTDIR\engine"
  RMDir /r "$INSTDIR\thirdparty"
  RMDir /r "$INSTDIR\runtime"
  RMDir /r "$INSTDIR\runtime_python"
  RMDir /r "$INSTDIR\installer"
  RMDir /r "$INSTDIR\assets"
  Delete "$INSTDIR\${EXE}"
  Delete "$INSTDIR\*.bat"
  Delete "$INSTDIR\*.md"
  Delete "$INSTDIR\README.txt"
  Delete "$INSTDIR\LICENSE"
  Delete "$INSTDIR\install_log.txt"
  Delete "$INSTDIR\Uninstall.exe"

  ; the models are large and reusable: keep them unless the user explicitly says otherwise
  ${If} ${FileExists} "$INSTDIR\models\*.*"
    MessageBox MB_YESNO|MB_ICONQUESTION|MB_DEFBUTTON2 "Also delete your downloaded depth models?$\r$\n$\r$\n$INSTDIR\models$\r$\n$\r$\nChoose No to keep them for a future install." IDNO keep_models
    RMDir /r "$INSTDIR\models"
    keep_models:
  ${EndIf}
  RMDir "$INSTDIR"

  DeleteRegKey HKCU "${UNINST_KEY}"
  DeleteRegKey HKCU "${APP_KEY}"
SectionEnd
