using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.IO.Compression;
using System.Net;
using System.Net.Sockets;
using System.Reflection;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Windows.Forms;

namespace CleanOSStudio
{
    public class ExtraApp
    {
        public string Id;
        public string CompName;
        public string Title;
        public string ZipPath;
        public bool IsHd;
        public string IconEntry;
    }

    public class StudioForm : Form
    {
        private readonly string cfgPath;
        private readonly List<ExtraApp> extraApps = new List<ExtraApp>();

        private TextBox txtIp, txtPass;
        private CheckBox chkXuper, chkRokuTube, chkPirate;
        private ListView lvExtra;
        private Label lblStatus;
        private Button btnDiscover, btnAddZip, btnRemoveZip, btnInstall, btnSaveZip, btnDirectInstall;

        public StudioForm()
        {
            string appDir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "CleanOSStudio");
            Directory.CreateDirectory(appDir);
            cfgPath = Path.Combine(appDir, "config.txt");
            InitUI();
            LoadConfig();
        }

        private void InitUI()
        {
            Text = "CleanOS Studio by wastrike · Constructor & Instalador Multi Dev Apps";
            Size = new Size(780, 610);
            MinimumSize = new Size(720, 560);
            StartPosition = FormStartPosition.CenterScreen;
            BackColor = Color.FromArgb(13, 10, 26);
            ForeColor = Color.FromArgb(248, 250, 252);
            Font = new Font("Segoe UI", 9.5f);
            AllowDrop = true;
            DragEnter += (s, e) => { if (e.Data.GetDataPresent(DataFormats.FileDrop)) e.Effect = DragDropEffects.Copy; };
            DragDrop += OnFileDrop;

            Controls.Add(new Label
            {
                Text = "CleanOS Studio  ·  Multi Dev Apps",
                Font = new Font("Segoe UI", 17f, FontStyle.Bold),
                ForeColor = Color.FromArgb(196, 181, 253),
                Location = new Point(22, 16),
                AutoSize = true
            });
            Controls.Add(new Label
            {
                Text = "Combina tus apps dev en un solo canal CleanOS e instálalo directo en tu Roku",
                ForeColor = Color.FromArgb(148, 163, 184),
                Location = new Point(24, 50),
                AutoSize = true
            });

            // 1. Roku Connection Panel
            var pnlRoku = new Panel
            {
                Location = new Point(22, 82),
                Size = new Size(720, 62),
                BackColor = Color.FromArgb(24, 19, 44),
                Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right
            };
            Controls.Add(pnlRoku);

            pnlRoku.Controls.Add(new Label { Text = "IP Roku:", Location = new Point(14, 21), AutoSize = true, ForeColor = Color.FromArgb(196, 181, 253) });
            txtIp = new TextBox { Location = new Point(78, 18), Width = 145, BackColor = Color.FromArgb(14, 11, 28), ForeColor = Color.White, BorderStyle = BorderStyle.FixedSingle };
            pnlRoku.Controls.Add(txtIp);

            btnDiscover = MakeBtn("Buscar Roku", new Point(234, 16), new Size(112, 28), Color.FromArgb(46, 36, 82));
            btnDiscover.Click += (s, e) => DiscoverRokuAsync();
            pnlRoku.Controls.Add(btnDiscover);

            pnlRoku.Controls.Add(new Label { Text = "Clave Dev:", Location = new Point(366, 21), AutoSize = true, ForeColor = Color.FromArgb(196, 181, 253) });
            txtPass = new TextBox { Location = new Point(442, 18), Width = 130, UseSystemPasswordChar = true, BackColor = Color.FromArgb(14, 11, 28), ForeColor = Color.White, BorderStyle = BorderStyle.FixedSingle };
            pnlRoku.Controls.Add(txtPass);

            btnDirectInstall = MakeBtn("Instalar .ZIP suelto", new Point(584, 16), new Size(122, 28), Color.FromArgb(30, 41, 59));
            btnDirectInstall.Click += OnDirectInstallClick;
            pnlRoku.Controls.Add(btnDirectInstall);

            // 2. Built-in Modules Panel
            var pnlMods = new Panel
            {
                Location = new Point(22, 156),
                Size = new Size(720, 68),
                BackColor = Color.FromArgb(24, 19, 44),
                Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right
            };
            Controls.Add(pnlMods);

            pnlMods.Controls.Add(new Label { Text = "Módulos integrados en CleanOS:", Location = new Point(14, 10), AutoSize = true, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold), ForeColor = Color.White });
            chkXuper = new CheckBox { Text = "XuperTV (TV / Películas / Series)", Checked = true, Location = new Point(16, 36), AutoSize = true, ForeColor = Color.FromArgb(233, 213, 255) };
            chkRokuTube = new CheckBox { Text = "RokuTube (YouTube Sin Anuncios)", Checked = true, Location = new Point(268, 36), AutoSize = true, ForeColor = Color.FromArgb(252, 165, 165) };
            chkPirate = new CheckBox { Text = "Barco Pirata (Relax)", Checked = true, Location = new Point(526, 36), AutoSize = true, ForeColor = Color.FromArgb(153, 246, 228) };
            pnlMods.Controls.Add(chkXuper);
            pnlMods.Controls.Add(chkRokuTube);
            pnlMods.Controls.Add(chkPirate);

            // 3. Extra Annexed ZIPs
            Controls.Add(new Label
            {
                Text = "Anexar tus propios .ZIP dentro de CleanOS (arrastra aquí o pulsa + Anexar):",
                Location = new Point(24, 238),
                AutoSize = true,
                Font = new Font("Segoe UI", 9.5f, FontStyle.Bold),
                ForeColor = Color.FromArgb(226, 232, 240)
            });

            lvExtra = new ListView
            {
                Location = new Point(22, 266),
                Size = new Size(720, 178),
                View = View.Details,
                FullRowSelect = true,
                BackColor = Color.FromArgb(24, 19, 44),
                ForeColor = Color.White,
                BorderStyle = BorderStyle.FixedSingle,
                Anchor = AnchorStyles.Top | AnchorStyles.Bottom | AnchorStyles.Left | AnchorStyles.Right
            };
            lvExtra.Columns.Add("App Anexada", 250);
            lvExtra.Columns.Add("Componente", 160);
            lvExtra.Columns.Add("Archivo .ZIP", 290);
            Controls.Add(lvExtra);

            btnAddZip = MakeBtn("+ Anexar App (.zip)", new Point(22, 456), new Size(170, 34), Color.FromArgb(21, 128, 61));
            btnAddZip.Anchor = AnchorStyles.Bottom | AnchorStyles.Left;
            btnAddZip.Click += OnAddExtraClick;
            Controls.Add(btnAddZip);

            btnRemoveZip = MakeBtn("Quitar seleccionada", new Point(204, 456), new Size(154, 34), Color.FromArgb(127, 29, 29));
            btnRemoveZip.Anchor = AnchorStyles.Bottom | AnchorStyles.Left;
            btnRemoveZip.Click += OnRemoveExtraClick;
            Controls.Add(btnRemoveZip);

            btnSaveZip = MakeBtn("Guardar .ZIP en PC", new Point(374, 456), new Size(164, 34), Color.FromArgb(51, 65, 85));
            btnSaveZip.Anchor = AnchorStyles.Bottom | AnchorStyles.Right;
            btnSaveZip.Click += (s, e) => BuildAndSaveZip();
            Controls.Add(btnSaveZip);

            btnInstall = MakeBtn("Generar e Instalar en Roku", new Point(550, 456), new Size(192, 34), Color.FromArgb(124, 58, 237));
            btnInstall.Font = new Font("Segoe UI", 9.5f, FontStyle.Bold);
            btnInstall.Anchor = AnchorStyles.Bottom | AnchorStyles.Right;
            btnInstall.Click += (s, e) => BuildAndInstallOnRoku();
            Controls.Add(btnInstall);

            lblStatus = new Label
            {
                Text = "Listo. Marca tus módulos, anexa cualquier .zip compatible y pulsa Generar e Instalar en Roku.",
                Location = new Point(22, 506),
                Size = new Size(720, 44),
                ForeColor = Color.FromArgb(148, 163, 184),
                Anchor = AnchorStyles.Bottom | AnchorStyles.Left | AnchorStyles.Right
            };
            Controls.Add(lblStatus);

            FormClosing += (s, e) => SaveConfig();
        }

        private Button MakeBtn(string text, Point loc, Size sz, Color bg)
        {
            var b = new Button { Text = text, Location = loc, Size = sz, BackColor = bg, ForeColor = Color.White, FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand };
            b.FlatAppearance.BorderSize = 0;
            return b;
        }

        private void SetStatus(string msg, Color? col = null)
        {
            if (InvokeRequired) { BeginInvoke(new Action(() => SetStatus(msg, col))); return; }
            lblStatus.Text = msg;
            lblStatus.ForeColor = col ?? Color.FromArgb(148, 163, 184);
        }

        private void LoadConfig()
        {
            if (!File.Exists(cfgPath)) return;
            try
            {
                var l = File.ReadAllLines(cfgPath);
                if (l.Length > 0) txtIp.Text = l[0].Trim();
                if (l.Length > 1) txtPass.Text = l[1].Trim();
            }
            catch { }
        }

        private void SaveConfig()
        {
            try { File.WriteAllLines(cfgPath, new[] { txtIp.Text.Trim(), txtPass.Text.Trim() }); } catch { }
        }

        private void OnFileDrop(object sender, DragEventArgs e)
        {
            var files = (string[])e.Data.GetData(DataFormats.FileDrop);
            if (files == null) return;
            foreach (var f in files)
                if (f.EndsWith(".zip", StringComparison.OrdinalIgnoreCase)) InspectAndAddExtra(f);
        }

        private void OnAddExtraClick(object sender, EventArgs e)
        {
            using (var dlg = new OpenFileDialog { Filter = "Canales Roku (*.zip)|*.zip", Multiselect = true, Title = "Anexar app dev de Roku (.zip) dentro de CleanOS" })
            {
                if (dlg.ShowDialog() != DialogResult.OK) return;
                foreach (var f in dlg.FileNames) InspectAndAddExtra(f);
            }
        }

        private void InspectAndAddExtra(string zipPath)
        {
            try
            {
                string title = Path.GetFileNameWithoutExtension(zipPath);
                string iconEntry = "";
                bool isHd = true;
                bool hasMainScene = false;
                using (var za = ZipFile.OpenRead(zipPath))
                {
                    var mf = za.GetEntry("manifest");
                    if (mf == null) { SetStatus("El archivo no tiene manifest de Roku.", Color.FromArgb(252, 165, 165)); return; }
                    using (var sr = new StreamReader(mf.Open(), Encoding.UTF8))
                    {
                        string ln;
                        while ((ln = sr.ReadLine()) != null)
                        {
                            int eq = ln.IndexOf('=');
                            if (eq <= 0) continue;
                            string k = ln.Substring(0, eq).Trim().ToLowerInvariant();
                            string v = ln.Substring(eq + 1).Trim();
                            if (k == "title" && v.Length > 0) title = v;
                            else if (k == "ui_resolutions" && v.ToLowerInvariant().Contains("fhd")) isHd = false;
                            else if ((k == "mm_icon_focus_fhd" || k == "mm_icon_focus_hd") && v.StartsWith("pkg:/")) iconEntry = v.Substring(5);
                        }
                    }
                    hasMainScene = (za.GetEntry("components/MainScene.xml") != null);
                }

                if (!hasMainScene)
                {
                    MessageBox.Show("'" + title + "' usa una arquitectura personalizada sin components/MainScene.xml. Puedes instalarla directo usando el botón 'Instalar .ZIP suelto'.", "CleanOS Studio", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    return;
                }

                string safeId = Regex.Replace(title.ToLowerInvariant(), "[^a-z0-9]+", "_").Trim('_');
                if (string.IsNullOrEmpty(safeId)) safeId = "app" + (extraApps.Count + 1);
                string comp = "Ext_" + safeId;

                extraApps.RemoveAll(x => x.Id == safeId);
                extraApps.Add(new ExtraApp { Id = safeId, CompName = comp, Title = title, ZipPath = zipPath, IsHd = isHd, IconEntry = iconEntry });
                RefreshExtraList();
                SetStatus("App anexada lista para compilar dentro de CleanOS: " + title, Color.FromArgb(134, 239, 172));
            }
            catch (Exception ex)
            {
                SetStatus("Error leyendo ZIP: " + ex.Message, Color.FromArgb(252, 165, 165));
            }
        }

        private void RefreshExtraList()
        {
            lvExtra.Items.Clear();
            foreach (var a in extraApps)
            {
                var it = new ListViewItem(a.Title);
                it.SubItems.Add(a.CompName);
                it.SubItems.Add(Path.GetFileName(a.ZipPath));
                it.Tag = a;
                lvExtra.Items.Add(it);
            }
        }

        private void OnRemoveExtraClick(object sender, EventArgs e)
        {
            if (lvExtra.SelectedItems.Count == 0) return;
            var a = (ExtraApp)lvExtra.SelectedItems[0].Tag;
            extraApps.Remove(a);
            RefreshExtraList();
            SetStatus("Quitada: " + a.Title);
        }

        private string BuildMergedZip()
        {
            string outZip = Path.Combine(Path.GetTempPath(), "CleanOS-Custom-" + DateTime.UtcNow.Ticks + ".zip");
            var asm = Assembly.GetExecutingAssembly();
            using (var rs = asm.GetManifestResourceStream("CleanOS-Super-by-wastrike.zip"))
            {
                if (rs == null) throw new Exception("Recurso CleanOS-Super-by-wastrike.zip no encontrado.");
                using (var fs = File.Create(outZip)) rs.CopyTo(fs);
            }

            var mods = new List<string>();
            if (chkXuper.Checked) mods.Add("xupertv");
            if (chkRokuTube.Checked) mods.Add("rokutube");
            if (chkPirate.Checked) mods.Add("pirate");

            using (var za = ZipFile.Open(outZip, ZipArchiveMode.Update))
            {
                var extraJson = new StringBuilder("[");
                for (int i = 0; i < extraApps.Count; i++)
                {
                    var ex = extraApps[i];
                    if (i > 0) extraJson.Append(",");
                    InjectExtraAppIntoZip(za, ex);
                    extraJson.Append("{\"comp\":\"").Append(JsonEsc(ex.CompName))
                             .Append("\",\"name\":\"").Append(JsonEsc(ex.Title))
                             .Append("\",\"iconUrl\":\"pkg:/images/cleanos/apps/app_").Append(ex.Id).Append(".png\"}");
                }
                extraJson.Append("]");

                var modJson = new StringBuilder("[");
                for (int i = 0; i < mods.Count; i++)
                {
                    if (i > 0) modJson.Append(",");
                    modJson.Append("\"").Append(mods[i]).Append("\"");
                }
                modJson.Append("]");

                var cfgEntry = za.GetEntry("source/custom_modules.json");
                if (cfgEntry != null) cfgEntry.Delete();
                var ne = za.CreateEntry("source/custom_modules.json");
                using (var sw = new StreamWriter(ne.Open(), new UTF8Encoding(false)))
                    sw.Write("{\"modules\":" + modJson + ",\"extra\":" + extraJson + "}");
            }
            return outZip;
        }

        private void InjectExtraAppIntoZip(ZipArchive dst, ExtraApp ex)
        {
            string imgPrefix = "images/ext_" + ex.Id + "/";
            string sndPrefix = "sounds/ext_" + ex.Id + "/";
            byte[] iconRaw = null;

            using (var src = ZipFile.OpenRead(ex.ZipPath))
            {
                foreach (var entry in src.Entries)
                {
                    if (string.IsNullOrEmpty(entry.Name)) continue;
                    string full = entry.FullName.Replace('\\', '/');
                    if (full.StartsWith("images/", StringComparison.OrdinalIgnoreCase))
                    {
                        string rel = full.Substring(7);
                        byte[] data = ReadAllBytes(entry);
                        if (full.Equals(ex.IconEntry, StringComparison.OrdinalIgnoreCase)) iconRaw = data;
                        WriteEntryBytes(dst, imgPrefix + rel, data);
                    }
                    else if (full.StartsWith("sounds/", StringComparison.OrdinalIgnoreCase))
                    {
                        string rel = full.Substring(7);
                        WriteEntryBytes(dst, sndPrefix + rel, ReadAllBytes(entry));
                    }
                    else if (full.Equals("components/MainScene.xml", StringComparison.OrdinalIgnoreCase))
                    {
                        string xml = Encoding.UTF8.GetString(ReadAllBytes(entry));
                        xml = Regex.Replace(xml, @"name=""MainScene""\s+extends=""Scene""", "name=\"" + ex.CompName + "\" extends=\"Group\"", RegexOptions.IgnoreCase);
                        xml = xml.Replace("pkg:/components/MainScene.brs", "pkg:/components/" + ex.CompName + ".brs");
                        xml = xml.Replace("pkg:/images/", "pkg:/" + imgPrefix);
                        xml = xml.Replace("pkg:/sounds/", "pkg:/" + sndPrefix);
                        if (ex.IsHd)
                        {
                            xml = xml.Replace("<children>", "<children>\n<Group scale=\"[1.5, 1.5]\">");
                            xml = xml.Replace("</children>", "</Group>\n</children>");
                        }
                        WriteEntryBytes(dst, "components/" + ex.CompName + ".xml", new UTF8Encoding(false).GetBytes(xml));
                    }
                    else if (full.Equals("components/MainScene.brs", StringComparison.OrdinalIgnoreCase))
                    {
                        string brs = Encoding.UTF8.GetString(ReadAllBytes(entry));
                        brs = brs.Replace("pkg:/images/", "pkg:/" + imgPrefix);
                        brs = brs.Replace("pkg:/sounds/", "pkg:/" + sndPrefix);
                        brs = Regex.Replace(brs, @"m\.top\.signalBeacon\([^\)]*\)", "' beacon omitted in module", RegexOptions.IgnoreCase);
                        WriteEntryBytes(dst, "components/" + ex.CompName + ".brs", new UTF8Encoding(false).GetBytes(brs));
                    }
                }
            }

            // Build crisp 440x248 rounded card PNG for CleanOS grid
            byte[] cardPng = BuildAppCardPng(ex.Title, iconRaw);
            WriteEntryBytes(dst, "images/cleanos/apps/app_" + ex.Id + ".png", cardPng);
        }

        private static byte[] BuildAppCardPng(string title, byte[] rawIcon)
        {
            using (var bmp = new Bitmap(440, 248, PixelFormat.Format32bppArgb))
            using (var g = Graphics.FromImage(bmp))
            using (var ms = new MemoryStream())
            {
                g.SmoothingMode = SmoothingMode.AntiAlias;
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.Clear(Color.Transparent);
                var p = new GraphicsPath();
                int r = 28, d = r * 2;
                p.AddArc(2, 2, d, d, 180, 90); p.AddArc(438 - d, 2, d, d, 270, 90);
                p.AddArc(438 - d, 246 - d, d, d, 0, 90); p.AddArc(2, 246 - d, d, d, 90, 90);
                p.CloseFigure();
                g.SetClip(p);
                using (var br = new LinearGradientBrush(new Rectangle(0, 0, 440, 248), Color.FromArgb(30, 41, 59), Color.FromArgb(15, 23, 42), 35))
                    g.FillPath(br, p);
                if (rawIcon != null && rawIcon.Length > 0)
                {
                    try
                    {
                        using (var ims = new MemoryStream(rawIcon))
                        using (var img = Image.FromStream(ims))
                            g.DrawImage(img, 0, 0, 440, 248);
                    }
                    catch { }
                }
                else
                {
                    using (var f = new Font("Segoe UI", 42f, FontStyle.Bold, GraphicsUnit.Pixel))
                    using (var sf = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center })
                        g.DrawString(title, f, Brushes.White, new RectangleF(16, 0, 408, 248), sf);
                }
                g.ResetClip();
                using (var pen = new Pen(Color.FromArgb(140, 255, 255, 255), 2.5f)) g.DrawPath(pen, p);
                bmp.Save(ms, ImageFormat.Png);
                return ms.ToArray();
            }
        }

        private static byte[] ReadAllBytes(ZipArchiveEntry e)
        {
            using (var s = e.Open())
            using (var ms = new MemoryStream()) { s.CopyTo(ms); return ms.ToArray(); }
        }

        private static void WriteEntryBytes(ZipArchive za, string name, byte[] data)
        {
            var old = za.GetEntry(name);
            if (old != null) old.Delete();
            var ne = za.CreateEntry(name);
            using (var s = ne.Open()) s.Write(data, 0, data.Length);
        }

        private static string JsonEsc(string s) { return (s ?? "").Replace("\\", "\\\\").Replace("\"", "\\\""); }

        private void BuildAndSaveZip()
        {
            using (var sfd = new SaveFileDialog { Filter = "Canal Roku (*.zip)|*.zip", FileName = "CleanOS-Personalizado.zip" })
            {
                if (sfd.ShowDialog() != DialogResult.OK) return;
                SetStatus("Generando paquete CleanOS personalizado...");
                ThreadPool.QueueUserWorkItem(_ =>
                {
                    try
                    {
                        string tmp = BuildMergedZip();
                        File.Copy(tmp, sfd.FileName, true);
                        try { File.Delete(tmp); } catch { }
                        SetStatus("Paquete guardado en: " + sfd.FileName, Color.FromArgb(134, 239, 172));
                    }
                    catch (Exception ex) { SetStatus("Error: " + ex.Message, Color.FromArgb(252, 165, 165)); }
                });
            }
        }

        private void BuildAndInstallOnRoku()
        {
            string ip = txtIp.Text.Trim(), pass = txtPass.Text.Trim();
            if (string.IsNullOrEmpty(ip) || string.IsNullOrEmpty(pass))
            {
                SetStatus("Escribe la IP del Roku y la contraseña Dev primero.", Color.FromArgb(252, 165, 165));
                return;
            }
            SaveConfig();
            SetStatus("Generando CleanOS personalizado e instalando en " + ip + "...");
            ThreadPool.QueueUserWorkItem(_ =>
            {
                string tmp = "";
                try
                {
                    tmp = BuildMergedZip();
                    string err;
                    bool ok = UploadZipToRoku(ip, pass, tmp, out err);
                    if (ok) SetStatus("¡CleanOS instalado con éxito en " + ip + "!", Color.FromArgb(134, 239, 172));
                    else SetStatus("Error instalando en Roku: " + err, Color.FromArgb(252, 165, 165));
                }
                catch (Exception ex) { SetStatus("Error: " + ex.Message, Color.FromArgb(252, 165, 165)); }
                finally { if (!string.IsNullOrEmpty(tmp)) try { File.Delete(tmp); } catch { } }
            });
        }

        private void OnDirectInstallClick(object sender, EventArgs e)
        {
            string ip = txtIp.Text.Trim(), pass = txtPass.Text.Trim();
            if (string.IsNullOrEmpty(ip) || string.IsNullOrEmpty(pass))
            {
                SetStatus("Escribe la IP del Roku y la contraseña Dev primero.", Color.FromArgb(252, 165, 165));
                return;
            }
            using (var dlg = new OpenFileDialog { Filter = "Canal Roku (*.zip)|*.zip", Title = "Instalar .ZIP directo en Roku" })
            {
                if (dlg.ShowDialog() != DialogResult.OK) return;
                SaveConfig();
                string zp = dlg.FileName;
                SetStatus("Instalando " + Path.GetFileName(zp) + " en " + ip + "...");
                ThreadPool.QueueUserWorkItem(_ =>
                {
                    string err;
                    bool ok = UploadZipToRoku(ip, pass, zp, out err);
                    if (ok) SetStatus("Instalado con éxito: " + Path.GetFileName(zp), Color.FromArgb(134, 239, 172));
                    else SetStatus("Error: " + err, Color.FromArgb(252, 165, 165));
                });
            }
        }

        private void DiscoverRokuAsync()
        {
            SetStatus("Buscando Roku en tu red Wi-Fi...");
            ThreadPool.QueueUserWorkItem(_ =>
            {
                try
                {
                    using (var udp = new UdpClient())
                    {
                        udp.Client.ReceiveTimeout = 2500;
                        var msg = Encoding.ASCII.GetBytes("M-SEARCH * HTTP/1.1\r\nHost: 239.255.255.250:1900\r\nMan: \"ssdp:discover\"\r\nST: roku:ecp\r\n\r\n");
                        udp.Send(msg, msg.Length, new IPEndPoint(IPAddress.Parse("239.255.255.250"), 1900));
                        var ep = new IPEndPoint(IPAddress.Any, 0);
                        var resp = Encoding.ASCII.GetString(udp.Receive(ref ep));
                        var m = Regex.Match(resp, @"http://([\d\.]+):8060", RegexOptions.IgnoreCase);
                        string ip = m.Success ? m.Groups[1].Value : ep.Address.ToString();
                        BeginInvoke(new Action(() => { txtIp.Text = ip; SaveConfig(); SetStatus("Roku encontrado en " + ip, Color.FromArgb(134, 239, 172)); }));
                    }
                }
                catch { SetStatus("No se detectó Roku automáticamente. Escribe la IP manual.", Color.FromArgb(252, 165, 165)); }
            });
        }

        private static bool UploadZipToRoku(string ip, string pass, string zipPath, out string err)
        {
            err = "";
            try
            {
                string url = "http://" + ip + "/plugin_install";
                var delReq = (HttpWebRequest)WebRequest.Create(url);
                delReq.Method = "POST"; delReq.Credentials = new NetworkCredential("rokudev", pass); delReq.Timeout = 10000;
                string b1 = "----CSDel" + DateTime.UtcNow.Ticks;
                delReq.ContentType = "multipart/form-data; boundary=" + b1;
                byte[] delBody = Encoding.UTF8.GetBytes("--" + b1 + "\r\nContent-Disposition: form-data; name=\"mysubmit\"\r\n\r\nDelete\r\n--" + b1 + "\r\nContent-Disposition: form-data; name=\"archive\"\r\n\r\n\r\n--" + b1 + "--\r\n");
                delReq.ContentLength = delBody.Length;
                using (var s = delReq.GetRequestStream()) s.Write(delBody, 0, delBody.Length);
                try { using (var r = delReq.GetResponse()) { } } catch { }

                var req = (HttpWebRequest)WebRequest.Create(url);
                req.Method = "POST"; req.Credentials = new NetworkCredential("rokudev", pass); req.Timeout = 40000;
                string b2 = "----CSInst" + DateTime.UtcNow.Ticks;
                req.ContentType = "multipart/form-data; boundary=" + b2;
                byte[] zb = File.ReadAllBytes(zipPath);
                byte[] p1 = Encoding.UTF8.GetBytes("--" + b2 + "\r\nContent-Disposition: form-data; name=\"mysubmit\"\r\n\r\nInstall\r\n--" + b2 + "\r\nContent-Disposition: form-data; name=\"archive\"; filename=\"app.zip\"\r\nContent-Type: application/zip\r\n\r\n");
                byte[] p2 = Encoding.UTF8.GetBytes("\r\n--" + b2 + "--\r\n");
                req.ContentLength = p1.Length + zb.Length + p2.Length;
                using (var s = req.GetRequestStream()) { s.Write(p1, 0, p1.Length); s.Write(zb, 0, zb.Length); s.Write(p2, 0, p2.Length); }
                using (var resp = (HttpWebResponse)req.GetResponse())
                using (var sr = new StreamReader(resp.GetResponseStream()))
                {
                    string html = sr.ReadToEnd();
                    if (html.IndexOf("Install Success", StringComparison.OrdinalIgnoreCase) >= 0 ||
                        html.IndexOf("Identical to previous", StringComparison.OrdinalIgnoreCase) >= 0) return true;
                    err = "Respuesta inesperada del Roku."; return false;
                }
            }
            catch (Exception ex) { err = ex.Message; return false; }
        }

        [STAThread]
        public static void Main()
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.Run(new StudioForm());
        }
    }
}
