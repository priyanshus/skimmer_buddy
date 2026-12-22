; Built by CI: iscc /DAppVersion=1.0.3 windows\installer\skimmer.iss
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif

[Setup]
AppName=Skimmer Buddy
AppVersion={#AppVersion}
DefaultDirName={autopf}\Skimmer Buddy
DefaultGroupName=Skimmer Buddy
PrivilegesRequired=lowest
OutputDir=..\..\build
OutputBaseFilename=SkimmerBuddy-Setup
Compression=lzma2
SolidCompression=yes
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\skimmer_buddy.exe

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{group}\Skimmer Buddy"; Filename: "{app}\skimmer_buddy.exe"
Name: "{autodesktop}\Skimmer Buddy"; Filename: "{app}\skimmer_buddy.exe"

[Run]
Filename: "{app}\skimmer_buddy.exe"; Description: "Launch Skimmer Buddy"; Flags: nowait postinstall skipifsilent
