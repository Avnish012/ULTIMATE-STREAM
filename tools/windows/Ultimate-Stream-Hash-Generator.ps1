# Ultimate Stream - Professional Admin Hash Generator for Windows 11
# Local scrypt generation compatible with admin-web/server.mjs.
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()

$script:Accent = [Drawing.Color]::FromArgb(70,120,255)
$script:Muted = [Drawing.Color]::FromArgb(153,169,193)
$script:Surface = [Drawing.Color]::FromArgb(21,30,48)
$script:Field = [Drawing.Color]::FromArgb(11,18,32)
$script:White = [Drawing.Color]::FromArgb(242,246,255)

$form = New-Object Windows.Forms.Form
$form.Text = "Ultimate Stream | Security Studio"
$form.Size = New-Object Drawing.Size(900,760)
$form.MinimumSize = New-Object Drawing.Size(900,760)
$form.MaximumSize = New-Object Drawing.Size(900,760)
$form.StartPosition = "CenterScreen"
$form.BackColor = [Drawing.Color]::FromArgb(8,13,24)
$form.ForeColor = $script:White
$form.Font = New-Object Drawing.Font("Segoe UI",10)
$form.AutoScaleMode = [Windows.Forms.AutoScaleMode]::None
$form.FormBorderStyle = "FixedSingle"
$form.MaximizeBox = $false

function Add-Label($parent,[string]$text,[int]$x,[int]$y,[int]$w,[int]$h,[float]$size=9,[Drawing.Color]$color=$script:Muted,[bool]$bold=$false) {
    $c = New-Object Windows.Forms.Label
    $c.Text = $text; $c.Location = New-Object Drawing.Point($x,$y); $c.Size = New-Object Drawing.Size($w,$h); $c.ForeColor = $color
    $style = [Drawing.FontStyle]::Regular
    if ($bold) { $style = [Drawing.FontStyle]::Bold }
    $c.Font = New-Object Drawing.Font("Segoe UI",$size,$style)
    $c.TextAlign = [Drawing.ContentAlignment]::MiddleLeft
    $c.UseCompatibleTextRendering = $true
    $parent.Controls.Add($c); return $c
}
function Add-Button($parent,[string]$text,[int]$x,[int]$y,[int]$w,[int]$h,[Drawing.Color]$color) {
    $c = New-Object Windows.Forms.Button
    $c.Text = $text; $c.Location = New-Object Drawing.Point($x,$y); $c.Size = New-Object Drawing.Size($w,$h)
    $c.FlatStyle = [Windows.Forms.FlatStyle]::Flat; $c.FlatAppearance.BorderSize = 0
    $c.BackColor = $color; $c.ForeColor = [Drawing.Color]::White
    $c.Font = New-Object Drawing.Font("Segoe UI",10,[Drawing.FontStyle]::Bold); $c.Cursor = [Windows.Forms.Cursors]::Hand
    $c.TextAlign = [Drawing.ContentAlignment]::MiddleCenter
    $c.UseCompatibleTextRendering = $true
    $parent.Controls.Add($c); return $c
}
function Add-TextBox($parent,[int]$x,[int]$y,[int]$w,[int]$h,[bool]$masked=$false) {
    $c = New-Object Windows.Forms.TextBox
    $c.Location = New-Object Drawing.Point($x,$y); $c.Size = New-Object Drawing.Size($w,$h)
    $c.BackColor = $script:Field; $c.ForeColor = $script:White
    $c.BorderStyle = [Windows.Forms.BorderStyle]::FixedSingle; $c.Font = New-Object Drawing.Font("Segoe UI",10)
    if ($masked) { $c.UseSystemPasswordChar = $true }
    $parent.Controls.Add($c); return $c
}
function Set-Status([string]$message,[string]$kind="info") {
    $status.Text = $message
    switch ($kind) {
        "success" { $status.ForeColor = [Drawing.Color]::FromArgb(104,220,165); $statusDot.BackColor = [Drawing.Color]::FromArgb(60,205,140) }
        "error" { $status.ForeColor = [Drawing.Color]::FromArgb(255,133,133); $statusDot.BackColor = [Drawing.Color]::FromArgb(235,85,85) }
        default { $status.ForeColor = [Drawing.Color]::FromArgb(160,190,245); $statusDot.BackColor = $script:Accent }
    }
}

$header = New-Object Windows.Forms.Panel
$header.Location = New-Object Drawing.Point(24,20); $header.Size = New-Object Drawing.Size(836,132)
$header.BackColor = [Drawing.Color]::FromArgb(18,29,50); $form.Controls.Add($header)
$logo = New-Object Windows.Forms.Panel
$logo.Location = New-Object Drawing.Point(22,22); $logo.Size = New-Object Drawing.Size(54,54)
$logo.BackColor = [Drawing.Color]::FromArgb(48,93,220); $header.Controls.Add($logo)
$logoText = Add-Label $logo "US" 0 14 54 28 17 ([Drawing.Color]::White) $true
$logoText.TextAlign = [Drawing.ContentAlignment]::MiddleCenter
Add-Label $header "ULTIMATE STREAM" 92 20 480 28 19 $script:White $true | Out-Null
Add-Label $header "SECURITY STUDIO  /  WINDOWS 11" 94 51 480 18 8 ([Drawing.Color]::FromArgb(130,158,201)) $true | Out-Null
Add-Label $header "Création du mot de passe administrateur" 22 91 600 25 14 $script:White $true | Out-Null
Add-Label $header "Traitement local : aucune donnée envoyée sur Internet" 520 96 290 18 8 ([Drawing.Color]::FromArgb(150,177,214)) | Out-Null

$card = New-Object Windows.Forms.Panel
$card.Location = New-Object Drawing.Point(24,170); $card.Size = New-Object Drawing.Size(836,370)
$card.BackColor = $script:Surface; $form.Controls.Add($card)
Add-Label $card "PARAMÈTRES ADMINISTRATEUR" 24 20 700 22 10 ([Drawing.Color]::FromArgb(126,165,255)) $true | Out-Null
Add-Label $card "Identifiant administrateur" 24 59 300 18 9 $script:Muted $true | Out-Null
$user = Add-TextBox $card 24 82 788 34
$user.Text = "Avnish"; $user.ReadOnly = $true; $user.BackColor = [Drawing.Color]::FromArgb(27,39,61)
Add-Label $card "Nouveau mot de passe" 24 137 400 18 9 $script:Muted $true | Out-Null
$pass = Add-TextBox $card 24 160 788 36 $true
$show = New-Object Windows.Forms.CheckBox
$show.Text = "Afficher le mot de passe saisi"; $show.Location = New-Object Drawing.Point(24,205); $show.Size = New-Object Drawing.Size(230,22)
$show.ForeColor = $script:Muted; $show.BackColor = $script:Surface; $show.Cursor = [Windows.Forms.Cursors]::Hand
$card.Controls.Add($show)
$strength = Add-Label $card "12 caractères minimum." 275 205 537 22 8 $script:Muted
Add-Label $card "Votre mot de passe reste sur cet ordinateur et n’est pas enregistré." 24 237 780 18 8 ([Drawing.Color]::FromArgb(132,149,174)) | Out-Null
$generate = Add-Button $card "CRÉER LE HASH" 24 280 788 48 $script:Accent

$out = New-Object Windows.Forms.Panel
$out.Location = New-Object Drawing.Point(24,556); $out.Size = New-Object Drawing.Size(836,122)
$out.BackColor = $script:Surface; $form.Controls.Add($out)
Add-Label $out "RÉSULTAT À COPIER DANS RENDER" 24 14 700 18 9 ([Drawing.Color]::FromArgb(126,165,255)) $true | Out-Null
$result = Add-TextBox $out 24 40 788 32
$result.ReadOnly = $true; $result.Font = New-Object Drawing.Font("Consolas",8); $result.BackColor = [Drawing.Color]::FromArgb(7,12,22)
$copy = Add-Button $out "COPIER LE RÉSULTAT" 24 82 190 29 ([Drawing.Color]::FromArgb(28,112,77))
$copy.Enabled = $false
$clear = Add-Button $out "TOUT EFFACER" 224 82 120 29 ([Drawing.Color]::FromArgb(49,61,82))

$statusDot = New-Object Windows.Forms.Panel
$statusDot.Location = New-Object Drawing.Point(27,700); $statusDot.Size = New-Object Drawing.Size(9,9); $statusDot.BackColor = $script:Accent
$form.Controls.Add($statusDot)
$status = Add-Label $form "Prêt. Node.js sera vérifié au moment de la création." 45 694 800 24 8 $script:Muted

$show.Add_CheckedChanged({ $pass.UseSystemPasswordChar = -not $show.Checked })
$pass.Add_TextChanged({
    $n = $pass.Text.Length
    if ($n -eq 0) { $strength.Text = "12 caractères minimum."; $strength.ForeColor = $script:Muted }
    elseif ($n -lt 12) { $strength.Text = "$n caractères • encore " + (12-$n) + " minimum requis"; $strength.ForeColor = [Drawing.Color]::FromArgb(255,158,130) }
    else { $strength.Text = "$n caractères • longueur minimale respectée"; $strength.ForeColor = [Drawing.Color]::FromArgb(104,220,165) }
})
$generate.Add_Click({
    $plain = $pass.Text
    if ([string]::IsNullOrWhiteSpace($plain) -or $plain.Length -lt 12) { Set-Status "Mot de passe trop court. Saisissez au moins 12 caractères." "error"; return }
    $node = Get-Command node.exe -ErrorAction SilentlyContinue
    if (-not $node) { Set-Status "Node.js est introuvable. Installez Node.js LTS, puis relancez l’outil." "error"; return }
    $nodePath = $node.Source
    if ([string]::IsNullOrWhiteSpace($nodePath)) { $nodePath = $node.Path }
    $generate.Enabled = $false; $generate.Text = "CRÉATION EN COURS..."
    $result.Clear(); $copy.Enabled = $false; Set-Status "Création sécurisée du hash en cours…" "info"
    [Windows.Forms.Application]::DoEvents()
    $proc = $null
    try {
        $js = "const{randomBytes,scryptSync}=require('node:crypto');let p='';process.stdin.setEncoding('utf8');process.stdin.on('data',c=>p+=c);process.stdin.on('end',()=>{const s=randomBytes(16).toString('hex');const h=scryptSync(p,s,64).toString('hex');process.stdout.write(s+':'+h);p='';});"
        $psi = New-Object Diagnostics.ProcessStartInfo
        $psi.FileName = $nodePath; $psi.Arguments = '-e "' + $js + '"'
        $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true
        $psi.RedirectStandardInput = $true; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
        $proc = New-Object Diagnostics.Process; $proc.StartInfo = $psi
        [void]$proc.Start()
        $proc.StandardInput.Write($plain); $proc.StandardInput.Close()
        $generated = $proc.StandardOutput.ReadToEnd(); $errorText = $proc.StandardError.ReadToEnd(); $proc.WaitForExit()
        if ($proc.ExitCode -ne 0 -or $generated -notmatch '^[a-fA-F0-9]{32}:[a-fA-F0-9]{128}$') { throw "Impossible de créer le hash avec Node.js. $errorText" }
        $result.Text = $generated; $copy.Enabled = $true
        Set-Status "Hash créé. Copiez-le, puis collez-le dans Render." "success"
    } catch { Set-Status ("Erreur : " + $_.Exception.Message) "error" }
    finally {
        $plain = $null
        if ($proc) { $proc.Dispose() }
        $pass.Clear(); $generate.Enabled = $true; $generate.Text = "CRÉER LE HASH"
    }
})
$copy.Add_Click({
    if (-not [string]::IsNullOrWhiteSpace($result.Text)) {
        [Windows.Forms.Clipboard]::SetText($result.Text)
        Set-Status "Résultat copié. Collez-le dans la variable ADMIN_PASSWORD_HASH sur Render." "success"
    }
})
$clear.Add_Click({
    $pass.Clear(); $result.Clear(); $copy.Enabled = $false
    Set-Status "Champs effacés." "info"
})
[void]$form.ShowDialog()
