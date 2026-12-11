# Generates KlyxVPN's actual NSIS wizard graphics from the app's existing logo.
# Requires no downloads. Uses the OS' GDI+ renderer and creates 24-bit BMPs.
$ErrorActionPreference = 'Stop'
$installer = Split-Path -Parent $MyInvocation.MyCommand.Path
$project = Split-Path -Parent $installer
$logo = Join-Path $project 'assets\brand\klyx_shield_256.png'
$art = Join-Path $installer 'artwork'
if (-not (Test-Path $logo)) { throw "Missing KlyxVPN brand logo: $logo" }
New-Item -ItemType Directory -Path $art -Force | Out-Null

Add-Type -ReferencedAssemblies 'System.Drawing' -TypeDefinition @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Drawing.Text;

public static class KlyxInstallerArtwork
{
    static readonly Color Navy = Color.FromArgb(8, 24, 54);
    static readonly Color Navy2 = Color.FromArgb(15, 54, 94);
    static readonly Color Blue = Color.FromArgb(0, 133, 243);
    static readonly Color Cyan = Color.FromArgb(37, 207, 252);
    static readonly Color White = Color.White;

    static void SaveBitmap(Bitmap bmp, String file)
    {
        bmp.Save(file, ImageFormat.Bmp);
        // Ensure proper 24-bit bitmap files for NSIS (no alpha).
        using (Image saved = Image.FromFile(file))
        {
            if (saved.Width != bmp.Width || saved.Height != bmp.Height)
                throw new Exception("Installer artwork dimensions invalid");
        }
    }

    static void Text(Graphics g, String text, float x, float y, float size,
                     Color color, bool bold)
    {
        using (Font font = new Font("Segoe UI", size,
                bold ? FontStyle.Bold : FontStyle.Regular, GraphicsUnit.Pixel))
        using (Brush brush = new SolidBrush(color))
        {
            g.DrawString(text, font, brush, x, y,
                StringFormat.GenericTypographic);
        }
    }

    static void Dot(Graphics g, float x, float y)
    {
        using (Brush fill = new SolidBrush(Cyan))
            g.FillEllipse(fill, x, y, 5f, 5f);
    }

    public static void Generate(String logoFile, String outputDir)
    {
        using (Image logo = Image.FromFile(logoFile))
        using (Bitmap side = new Bitmap(164, 314, PixelFormat.Format24bppRgb))
        using (Graphics g = Graphics.FromImage(side))
        {
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.PixelOffsetMode = PixelOffsetMode.HighQuality;
            g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;

            Rectangle whole = new Rectangle(0, 0, side.Width, side.Height);
            using (LinearGradientBrush bg = new LinearGradientBrush(
                whole, Navy, Navy2, LinearGradientMode.Vertical))
                g.FillRectangle(bg, whole);
            using (Pen trim = new Pen(Color.FromArgb(34, 75, 178, 254), 1))
            {
                g.DrawEllipse(trim, -87, 164, 270, 280);
                g.DrawEllipse(trim, -68, 184, 245, 249);
                g.DrawEllipse(trim, -48, 202, 210, 212);
            }
            using (Brush glow = new SolidBrush(Color.FromArgb(24, 8, 173, 243)))
            {
                g.FillEllipse(glow, -62, -90, 242, 232);
                g.FillEllipse(glow, 91, 209, 122, 140);
            }
            using (Pen accent = new Pen(Cyan, 3))
                g.DrawLine(accent, 17, 155, 53, 155);
            g.DrawImage(logo, new Rectangle(42, 26, 80, 80));
            Text(g, "KlyxVPN", 17, 120, 23, White, true);
            Text(g, "CLASSIC DESKTOP", 17, 163, 9,
                 Color.FromArgb(176, 215, 235), true);
            Text(g, "YOUR CONNECTION.", 17, 208, 10,
                 Color.FromArgb(233, 246, 255), true);
            Text(g, "YOUR PRIVACY.", 17, 225, 10, Cyan, true);
            Dot(g, 17, 269);
            Text(g, "WIREGUARD", 28, 266, 8,
                 Color.FromArgb(208, 226, 240), true);
            Dot(g, 17, 288);
            Text(g, "SECURE BY DESIGN", 28, 285, 8,
                 Color.FromArgb(208, 226, 240), true);
            SaveBitmap(side, System.IO.Path.Combine(outputDir, "welcome.bmp"));
            side.Save(System.IO.Path.Combine(outputDir, "welcome-preview.png"),
                      ImageFormat.Png);
        }

        using (Image logo = Image.FromFile(logoFile))
        using (Bitmap header = new Bitmap(150, 57, PixelFormat.Format24bppRgb))
        using (Graphics g = Graphics.FromImage(header))
        {
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.TextRenderingHint = TextRenderingHint.ClearTypeGridFit;
            Rectangle whole = new Rectangle(0, 0, 150, 57);
            using (LinearGradientBrush bg = new LinearGradientBrush(
                whole, Color.FromArgb(255, 255, 255),
                Color.FromArgb(232, 244, 255), LinearGradientMode.Horizontal))
                g.FillRectangle(bg, whole);
            Text(g, "KlyxVPN", 7, 13, 15, Navy, true);
            Text(g, "SECURE DESKTOP", 7, 36, 7,
                 Color.FromArgb(87, 117, 146), true);
            g.DrawImage(logo, new Rectangle(105, 8, 40, 40));
            SaveBitmap(header, System.IO.Path.Combine(outputDir, "header.bmp"));
            header.Save(System.IO.Path.Combine(outputDir, "header-preview.png"),
                        ImageFormat.Png);
        }
    }
}
'@

[KlyxInstallerArtwork]::Generate($logo, $art)
foreach ($item in @(@('welcome.bmp', 164, 314), @('header.bmp', 150, 57))) {
    $file = Join-Path $art $item[0]
    $img = [System.Drawing.Bitmap]::FromFile($file)
    try {
        if ($img.Width -ne $item[1] -or $img.Height -ne $item[2]) { throw "Wrong bitmap dimensions: $file" }
        if ($img.PixelFormat.ToString() -ne 'Format24bppRgb') { throw "Wrong bitmap pixel format: $file" }
        Write-Output ("ART_READY=" + $item[0] + " " + $img.Width + "x" + $img.Height + " 24bit")
    } finally { $img.Dispose() }
}
