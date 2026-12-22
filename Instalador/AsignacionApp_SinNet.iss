; Instalador LIGERO de AsignacionApp (Inno Setup 6): NO incluye .NET, el equipo debe tener instalado
; ".NET Desktop Runtime 9" (x64). Si no lo tiene, el instalador avisa y ofrece abrir la página de descarga.
; Antes de compilar, publicar la app EN CARPETA sin .NET. Desde la carpeta del proyecto:
;   dotnet publish -c Release -r win-x64 --self-contained false -o bin/PublicadoSinNet
; Compilar: abrir este archivo en Inno Setup y presionar Ctrl+F9, o desde terminal:
;   "%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe" AsignacionApp_SinNet.iss

#define MiApp      "Asignación Inbursa"
#define MiVersion  "1.0.0"
#define MiEmpresa  "Asignación Inbursa"
#define MiExe      "AsignacionApp.exe"

[Setup]
; Mismo AppId que el instalador completo: es la misma app, una versión actualiza/reemplaza a la otra. NO cambiarlo
AppId={{123EA23F-361B-4083-B232-9C31ED23C76C}
AppName={#MiApp}
AppVersion={#MiVersion}
AppPublisher={#MiEmpresa}
DefaultDirName={autopf}\AsignacionApp
DefaultGroupName={#MiApp}
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\{#MiExe}
UninstallDisplayName={#MiApp}
; Se instala para el usuario actual: no pide permisos de administrador
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
OutputDir=Salida
OutputBaseFilename=Instalar_AsignacionApp_{#MiVersion}_SinNet
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
; Si la app está abierta al actualizar, pide cerrarla
CloseApplications=yes

[Languages]
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"

[Tasks]
Name: "escritorio"; Description: "Crear acceso directo en el Escritorio"; GroupDescription: "Accesos directos:"

[Files]
; Carpeta publicada sin .NET (exe + DLL de la app); el .pdb solo sirve para depurar
Source: "..\AsignacionApp\bin\PublicadoSinNet\*"; Excludes: "*.pdb"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MiApp}"; Filename: "{app}\{#MiExe}"
Name: "{group}\Desinstalar {#MiApp}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MiApp}"; Filename: "{app}\{#MiExe}"; Tasks: escritorio

[Run]
Filename: "{app}\{#MiExe}"; Description: "Abrir {#MiApp} ahora"; Flags: nowait postinstall skipifsilent

[Code]
// .NET Desktop Runtime 9 se instala en C:\Program Files\dotnet\shared\Microsoft.WindowsDesktop.App\9.x.x
function DotNet9Instalado: Boolean;
var
  Busqueda: TFindRec;
begin
  Result := FindFirst(ExpandConstant('{commonpf64}\dotnet\shared\Microsoft.WindowsDesktop.App\9.*'), Busqueda);
  if Result then
    FindClose(Busqueda);
end;

function InitializeSetup: Boolean;
var
  CodigoError: Integer;
begin
  Result := True;
  if not DotNet9Instalado then
  begin
    if MsgBox('Para usar {#MiApp} el equipo necesita ".NET Desktop Runtime 9" (x64), y no está instalado.' + #13#10 + #13#10 +
              'Instálelo primero y después vuelva a ejecutar este instalador.' + #13#10 + #13#10 +
              '¿Desea abrir la página de descarga de Microsoft?', mbConfirmation, MB_YESNO) = IDYES then
      ShellExec('open', 'https://dotnet.microsoft.com/download/dotnet/9.0', '', '', SW_SHOWNORMAL, ewNoWait, CodigoError);
    Result := False;
  end;
end;
