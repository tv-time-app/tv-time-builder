[Setup]
AppId=app.tvtime.desktop
AppName=TV Time
AppVersion={#Version}
AppPublisher=TV Time
AppPublisherURL=https://github.com/tv-time-app/tv-time
AppUpdatesURL=https://github.com/tv-time-app/tv-time/releases/latest
DefaultDirName={localappdata}\Programs\TV Time
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DisableProgramGroupPage=yes
WizardStyle=modern
SetupIconFile=..\..\app\assets\TVTime.ico
UninstallDisplayIcon={app}\tv-time.exe
OutputDir=..\..\dist
OutputBaseFilename=TV-Time-{#Version}-Windows-x64-Setup
Compression=lzma2
SolidCompression=yes
CloseApplications=yes
RestartApplications=no

[Files]
Source: "..\..\payload\tv-time.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\payload\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\payload\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\payload\SOURCE"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\payload\assets\OFL.txt"; DestDir: "{app}\assets"; Flags: ignoreversion

[Tasks]
Name: desktopicon; Description: "{cm:CreateDesktopIcon}"; Flags: unchecked

[Icons]
Name: "{userprograms}\TV Time"; Filename: "{app}\tv-time.exe"
Name: "{userdesktop}\TV Time"; Filename: "{app}\tv-time.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\tv-time.exe"; Description: "{cm:LaunchProgram,TV Time}"; Flags: postinstall nowait skipifsilent
