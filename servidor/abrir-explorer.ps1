# Seleciona um arquivo no Explorer que já estiver aberto nessa pasta; se não houver, abre um.
$arq = $env:ARQ_ABRIR
$pasta = Split-Path $arq
$nome = Split-Path $arq -Leaf
$achou = $null
try {
  $sh = New-Object -ComObject Shell.Application
  foreach ($w in $sh.Windows()) {
    try { if ($w.Document -and ($w.Document.Folder.Self.Path -ieq $pasta)) { $achou = $w; break } } catch {}
  }
} catch {}
if ($achou) {
  try {
    $achou.Document.SelectItem($achou.Document.Folder.ParseName($nome), 29)
    Add-Type -Name Jan -Namespace Atlas -MemberDefinition '[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h,int c); [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);'
    $h = [IntPtr]$achou.HWND
    [Atlas.Jan]::ShowWindow($h, 9) | Out-Null
    [Atlas.Jan]::SetForegroundWindow($h) | Out-Null
    exit 0
  } catch {}
}
Start-Process explorer.exe -ArgumentList "/select,`"$arq`""
