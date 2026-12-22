namespace InstaladorApp;

/// <summary>Ventana única del instalador: confirma, instala y ofrece abrir la app.</summary>
public sealed class VentanaInstalar : Form
{
    private readonly Label _mensaje;
    private readonly CheckBox _escritorio;
    private readonly Button _instalar;
    private readonly Button _cancelar;

    public VentanaInstalar()
    {
        Text = $"Instalar {Instalacion.NombreApp}";
        FormBorderStyle = FormBorderStyle.FixedDialog;
        MaximizeBox = false;
        MinimizeBox = false;
        StartPosition = FormStartPosition.CenterScreen;
        AutoScaleMode = AutoScaleMode.Dpi;
        Font = new Font("Segoe UI", 10f);
        ClientSize = new Size(480, 210);
        ShowIcon = false;

        var titulo = new Label
        {
            Text = $"{Instalacion.NombreApp} {Instalacion.Version}",
            Font = new Font("Segoe UI Semibold", 14f),
            AutoSize = true,
            Location = new Point(20, 18)
        };
        _mensaje = new Label
        {
            Text = $"Se instalará en este equipo, en:\n{Instalacion.Destino}",
            Location = new Point(20, 60),
            Size = new Size(440, 50)
        };
        _escritorio = new CheckBox
        {
            Text = "Crear acceso directo en el Escritorio",
            Checked = true,
            AutoSize = true,
            Location = new Point(20, 118)
        };
        _instalar = new Button { Text = "Instalar", Size = new Size(110, 34), Location = new Point(234, 160) };
        _cancelar = new Button { Text = "Cancelar", Size = new Size(110, 34), Location = new Point(352, 160), DialogResult = DialogResult.Cancel };

        _instalar.Click += async (_, _) => await InstalarAsync();
        AcceptButton = _instalar;
        CancelButton = _cancelar;
        Controls.AddRange([titulo, _mensaje, _escritorio, _instalar, _cancelar]);
    }

    private async Task InstalarAsync()
    {
        if (Instalacion.AppAbierta())
        {
            MessageBox.Show(this, $"{Instalacion.NombreApp} está abierta. Ciérrela y presione Instalar de nuevo.",
                Text, MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        _instalar.Enabled = _cancelar.Enabled = _escritorio.Enabled = false;
        UseWaitCursor = true;
        var progreso = new Progress<string>(texto => _mensaje.Text = texto);
        bool crearEscritorio = _escritorio.Checked;

        try
        {
            await Task.Run(() => Instalacion.Instalar(crearEscritorio, progreso));
        }
        catch (Exception ex)
        {
            UseWaitCursor = false;
            MessageBox.Show(this, $"No se pudo completar la instalación.\n\n{ex.Message}",
                Text, MessageBoxButtons.OK, MessageBoxIcon.Error);
            _instalar.Enabled = _cancelar.Enabled = _escritorio.Enabled = true;
            _mensaje.Text = $"Se instalará en este equipo, en:\n{Instalacion.Destino}";
            return;
        }

        UseWaitCursor = false;
        var abrir = MessageBox.Show(this, $"{Instalacion.NombreApp} se instaló correctamente.\n\n¿Desea abrirla ahora?",
            Text, MessageBoxButtons.YesNo, MessageBoxIcon.Information);
        if (abrir == DialogResult.Yes)
            Instalacion.AbrirApp();
        Close();
    }
}
