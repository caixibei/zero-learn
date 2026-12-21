# zero-learn：交卷截图。
# 用法：powershell.exe -NoProfile -ExecutionPolicy Bypass -File capture_screen.ps1 -OutDir <目录> [-Countdown 3]
# 作用：先弹置顶倒计时，提示学习者切到目标窗口；倒计时结束后按显示器逐张截图，输出文件路径。
# 约束：只在学习者明确交卷后调用；脚本本身不常驻、不连续截图。

param(
  [Parameter(Mandatory = $true)][string]$OutDir,
  [int]$Countdown = 3
)

$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# 高分屏缩放下按物理像素截图，否则截出的文字会糊、坐标会偏
try {
  Add-Type @"
using System.Runtime.InteropServices;
public class ZeroLearnDpi {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
}
"@
  [ZeroLearnDpi]::SetProcessDPIAware() | Out-Null
} catch {
}

# 倒计时提示：置顶小窗，提示学习者现在切窗；窗口在截图前关闭，不会出现在截图里
$form = New-Object System.Windows.Forms.Form
$form.Text = 'zero-learn 交卷'
$form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedToolWindow
$form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
$form.TopMost = $true
$form.Width = 460
$form.Height = 130
$form.ShowInTaskbar = $false

$label = New-Object System.Windows.Forms.Label
$label.Dock = [System.Windows.Forms.DockStyle]::Fill
$label.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter
$label.Font = New-Object System.Drawing.Font('Microsoft YaHei', 13)
$form.Controls.Add($label)
$form.Show()

# 每秒处理一次消息循环，保证倒计时可见、窗口不假死
for ($remaining = $Countdown; $remaining -ge 1; $remaining--) {
  $label.Text = "即将截图，请切到目标窗口（IDEA / DBeaver）`r`n$remaining 秒"
  $form.Refresh()
  $deadline = (Get-Date).AddSeconds(1)
  while ((Get-Date) -lt $deadline) {
    [System.Windows.Forms.Application]::DoEvents()
    Start-Sleep -Milliseconds 50
  }
}
$form.Close()

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$index = 1

# 逐显示器截图：多屏时每张保持原分辨率，合成一张再缩小会让文字无法判读
foreach ($screen in [System.Windows.Forms.Screen]::AllScreens) {
  $bounds = $screen.Bounds
  $bitmap = New-Object -TypeName System.Drawing.Bitmap -ArgumentList $bounds.Width, $bounds.Height
  $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
  try {
    $graphics.CopyFromScreen($bounds.X, $bounds.Y, 0, 0, $bitmap.Size)
    $path = Join-Path $OutDir ("{0}-m{1}.png" -f $stamp, $index)
    $bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    Write-Output $path
  } finally {
    $graphics.Dispose()
    $bitmap.Dispose()
  }
  $index++
}
