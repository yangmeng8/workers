; Auto Bet Windows 安装包脚本
; 编译：ISCC.exe windows\installer.iss
; 产物：dist\AutoBet-Setup-<版本>.exe

#define MyAppName "Auto Bet"
#define MyAppVersion "1.0.0"
#define MyAppExeName "workers.exe"
; WebView2 Runtime 的产品注册表键 GUID
#define WebView2RegKey "{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}"

[Setup]
AppId={{7E1A2C4B-9D3F-4E86-A5C7-1F2B3D4E5F60}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher=Auto Bet
DefaultDirName={autopf}\workers
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
OutputDir=D:\app\workers\dist
OutputBaseFilename=AutoBet-Setup-{#MyAppVersion}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
UninstallDisplayIcon={app}\{#MyAppExeName}

[Files]
Source: "D:\app\workers\build\windows\x64\runner\Release\*"; DestDir: "{app}"; \
  Flags: recursesubdirs ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; \
  Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; \
  GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#MyAppName}}"; \
  Flags: nowait postinstall skipifsilent

[Code]
// 检测 WebView2 Runtime（Win11 / 装过 Edge 的 Win10 自带），缺失时提示测试人员
function WebView2RuntimeInstalled(): Boolean;
begin
  Result :=
    RegKeyExists(HKLM, 'SOFTWARE\Microsoft\EdgeUpdate\Clients\{#WebView2RegKey}') or
    RegKeyExists(HKCU, 'SOFTWARE\Microsoft\EdgeUpdate\Clients\{#WebView2RegKey}') or
    RegKeyExists(HKLM, 'SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{#WebView2RegKey}');
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := '';
  if not WebView2RuntimeInstalled() then
    MsgBox('检测到系统未安装 WebView2 Runtime，应用可能无法显示网页。' + #13#10 +
           '请先安装 WebView2 Runtime：https://developer.microsoft.com/microsoft-edge/webview2/',
           mbCriticalError, MB_OK);
end;
