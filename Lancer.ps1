# Ouvre 404: Limit Not Found dans une petite fenetre Edge et l'epingle au-dessus de toutes les applis.
# Si un fichier adresse.txt est a cote, on ouvre la version en ligne (toujours a jour) ;
# sinon, on ouvre le index.html local.
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$adresse = Join-Path $here 'adresse.txt'
if (Test-Path $adresse) {
  $url = (Get-Content $adresse -TotalCount 1).Trim()
} else {
  $url = 'file:///' + ($here -replace '\\', '/') + '/index.html'
}
Start-Process msedge -ArgumentList "--app=`"$url`"", '--window-size=380,600'

Add-Type @"
using System; using System.Text; using System.Runtime.InteropServices;
public static class DcWin {
  public delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc cb, IntPtr l);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint f);
  public static IntPtr Find(string title){
    IntPtr found = IntPtr.Zero;
    EnumWindows((h, l) => {
      if(!IsWindowVisible(h)) return true;
      var sb = new StringBuilder(256); GetWindowText(h, sb, 256);
      if(sb.ToString() == title){ found = h; return false; }
      return true;
    }, IntPtr.Zero);
    return found;
  }
}
"@

# Attend que la fenetre apparaisse (15 s max, le temps de charger la page), puis la passe "toujours au premier plan"
for ($i = 0; $i -lt 60; $i++) {
  $h = [DcWin]::Find('404: Limit Not Found')
  if ($h -ne [IntPtr]::Zero) {
    [DcWin]::SetWindowPos($h, [IntPtr](-1), 0, 0, 0, 0, 0x0003) | Out-Null  # HWND_TOPMOST, sans bouger ni redimensionner
    break
  }
  Start-Sleep -Milliseconds 250
}
