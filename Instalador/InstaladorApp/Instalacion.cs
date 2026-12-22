using System.Diagnostics;
using System.IO.Compression;
using System.Reflection;
using Microsoft.Win32;

namespace InstaladorApp;

/// <summary>
/// Instala la app para el usuario actual: extrae app.zip en %LOCALAPPDATA%\Programs\AsignacionApp,
/// crea accesos directos y la registra en "Aplicaciones instaladas" (se desinstala con Desinstalar.cmd).
/// </summary>
public static class Instalacion
{
    public const string NombreApp = "Asignación Inbursa";
    private const string NombreProceso = "AsignacionApp";
    private const string ClaveDesinstalar = @"Software\Microsoft\Windows\CurrentVersion\Uninstall\AsignacionApp";

    public static string Version { get; } =
        Assembly.GetExecutingAssembly().GetName().Version?.ToString(3) ?? "1.0.0";

    public static string Destino { get; } = Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Programs", "AsignacionApp");

    public static string Exe => Path.Combine(Destino, "AsignacionApp.exe");

    private static string AccesoEscritorio => Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory), NombreApp + ".lnk");

    private static string AccesoInicio => Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.Programs), NombreApp + ".lnk");

    public static bool AppAbierta() => Process.GetProcessesByName(NombreProceso).Length > 0;

    public static void Instalar(bool crearAccesoEscritorio, IProgress<string> progreso)
    {
        progreso.Report("Copiando archivos...");
        // Al actualizar se borra la versión anterior para no dejar archivos viejos
        if (Directory.Exists(Destino))
            Directory.Delete(Destino, recursive: true);
        Directory.CreateDirectory(Destino);

        using (var paquete = Assembly.GetExecutingAssembly().GetManifestResourceStream("app.zip")
                             ?? throw new InvalidOperationException("El instalador está dañado: no contiene los archivos de la aplicación."))
        using (var zip = new ZipArchive(paquete, ZipArchiveMode.Read))
        {
            zip.ExtractToDirectory(Destino, overwriteFiles: true);
        }

        progreso.Report("Creando accesos directos...");
        CrearAcceso(AccesoInicio);
        if (crearAccesoEscritorio)
            CrearAcceso(AccesoEscritorio);
        else if (File.Exists(AccesoEscritorio))
            File.Delete(AccesoEscritorio);

        progreso.Report("Registrando la aplicación...");
        Registrar();
    }

    public static void AbrirApp() =>
        Process.Start(new ProcessStartInfo(Exe) { WorkingDirectory = Destino, UseShellExecute = true });

    private static void CrearAcceso(string ruta)
    {
        // WScript.Shell es la forma estándar de crear un .lnk sin librerías extra
        var tipo = Type.GetTypeFromProgID("WScript.Shell")
                   ?? throw new InvalidOperationException("No se pudo crear el acceso directo.");
        dynamic shell = Activator.CreateInstance(tipo)!;
        var acceso = shell.CreateShortcut(ruta);
        acceso.TargetPath = Exe;
        acceso.WorkingDirectory = Destino;
        acceso.IconLocation = Exe + ",0";
        acceso.Save();
    }

    private static void Registrar()
    {
        long tamanoKb = new DirectoryInfo(Destino).EnumerateFiles("*", SearchOption.AllDirectories).Sum(f => f.Length) / 1024;

        using var clave = Registry.CurrentUser.CreateSubKey(ClaveDesinstalar);
        clave.SetValue("DisplayName", NombreApp);
        clave.SetValue("DisplayVersion", Version);
        clave.SetValue("Publisher", NombreApp);
        clave.SetValue("DisplayIcon", Exe);
        clave.SetValue("InstallLocation", Destino);
        clave.SetValue("UninstallString", $"\"{Path.Combine(Destino, "Desinstalar.cmd")}\"");
        clave.SetValue("EstimatedSize", (int)tamanoKb, RegistryValueKind.DWord);
        clave.SetValue("NoModify", 1, RegistryValueKind.DWord);
        clave.SetValue("NoRepair", 1, RegistryValueKind.DWord);
    }
}
