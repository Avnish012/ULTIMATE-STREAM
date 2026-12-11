# Ultimate Stream - Generateur de hash administrateur pour Windows 11
# Le hash est calcule localement avec Node.js crypto.scrypt (format du serveur).
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()

$form = New-Object Windows.Forms.Form
$form.Text = "Ultimate Stream | Generateur de hash"
$form.Size = New-Object Drawing.Size(790, 650)
$form.MinimumSize = New-Object Drawing.Size(790, 650)
$form.MaximumSize = New-Object Drawing.Size(790, 650)
$form.StartPosition = "CenterScreen"
$form.BackColor = [Drawing.Color]::FromArgb(9, 13, 24)
$form.ForeColor = [Drawing.Color]::White
$form.Font = New-Object Drawing.Font("Segoe UI", 10)
$form.FormBorderStyle = "FixedSingle"
$form.MaximizeBox = $false

function Label($parent, $text, $x, $y, $w, $h, $size, $color, $bold=$false) {
    $c = New-Object Windows.Forms.Label
    $c.Text = $text
    $c.Location = New-Object Drawing.Point($x,$y)
    $c.Size = New-Object Drawing.Size($w,$h)
    $c.ForeColor = $color
    $style = [Drawing.FontStyle]::Regular
    if ($bold) { $style = [Drawing.FontStyle]::Bold }
    $c.Font = New-Object Drawing.Font("Segoe UI",$size,$style)
    $parent.Controls.Add($c)
    return $c
}
function Panel($parent, $x, $y, $w, $h, $color) {
    $p = New-Object Windows.Forms.Panel
    $p.Location = New-Object Drawing.Point($x,$y)
    $p.Size = New-Object Drawing.Size($w,$h)
    $p.BackColor = $color
    $parent.Controls.Add($p)
    return $p
}
function Button($parent, $text, $x, $y, $w, $h, $color) {
    $b = New-Object Windows.Forms.Button
    $b.Text = $text
    $b.Location = New-Object Drawing.Point($x,$y)
    $b.Size = New-Object Drawing.Size($w,$h)
    $b.FlatStyle = "Flat"
    $b.FlatAppearance.BorderSize = 0
    $b.BackColor = $color
    $b.ForeColor = [Drawing.Color]::White
    $b.Font = New-Object Drawing.Font("Segoe UI",10,[Drawing.FontStyle]::Bold)
    $b.Cursor = [Windows.Forms.Cursors]::Hand
    $parent.Controls.Add($b)
    return $b
}

$header = Panel $form 22 20 730 142 ([Drawing.Color]::FromArgb(18,28,47))
$logo = Label $header "US" 22 20 48 48 17 ([Drawing.Color]::White) $true
$logo.BackColor = [Drawing.Color]::FromArgb(37,99,235)
$logo.TextAlign = "MiddleCenter"
Label $header "ULTIMATE STREAM" 84 20 500 30 20 ([Drawing.Color]::White) $true | Out-Null
Label $header "ADMIN SECURITY TOOL  /  WINDOWS 11" 86 52 500 18 9 ([Drawing.Color]::FromArgb(147,164,190)) $true | Out-Null
Label $header "Générateur de hash sécurisé" 22 83 650 30 19 ([Drawing.Color]::White) $true | Out-Null
Label $header "Création locale avec Node.js • aucun envoi sur Internet" 22 116 680 18 9 ([Drawing.Color]::FromArgb(165,180,202)) | Out-Null

$card = Panel $form 22 180 730 270 ([Drawing.Color]::FromArgb(17,26,43))
Label $card "01  /  IDENTIFIANT ADMIN" 22 17 680 20 10 ([Drawing.Color]::FromArgb(125,170,255)) $true | Out-Null
$user = New-Object Windows.Forms.TextBox
$user.Location = New-Object Drawing.Point(22,43)
$user.Size = New-Object Drawing.Size(680,32)
$user.Text = "Avnish"
$user.ReadOnly = $true
$user.BackColor = [Drawing.Color]::FromArgb(29,40,60)
$user.ForeColor = [Drawing.Color]::White
$user.BorderStyle = "FixedSingle"
$user.Font = New-Object Drawing.Font("Segoe UI",11)
$card.Controls.Add($user)
Label $card "À configurer dans Render : ADMIN_USERNAME" 24 78 680 18 9 ([Drawing.Color]::FromArgb(137,153,176)) | Out-Null
Label $card "02  /  NOUVEAU MOT DE PASSE" 22 111 680 20 10 ([Drawing.Color]::FromArgb(125,170,255)) $true | Out-Null
$pass = New-Object Windows.Forms.TextBox
$pass.Location = New-Object Drawing.Point(22,137)
$pass.Size = New-Object Drawing.Size(680,34)
$pass.UseSystemPasswordChar = $true
$pass.BackColor = [Drawing.Color]::FromArgb(29,40,60)
$pass.ForeColor = [Drawing.Color]::White
$pass.BorderStyle = "FixedSingle"
$pass.Font = New-Object Drawing.Font("Segoe UI",11)
$card.Controls.Add($pass)
Label $card "12 caractères minimum. Utilise un mot de passe neuf et unique." 24 176 680 18 9 ([Drawing.Color]::FromArgb(137,153,176)) | Out-Null
$generate = Button $card "GÉNÉRER LE HASH" 22 211 680 40 ([Drawing.Color]::FromArgb(37,99,235))

$outCard = Panel $form 22 466 730 120 ([Drawing.Color]::FromArgb(17,26,43))
Label $outCard "03  /  HASH À COLLER DANS RENDER" 22 13 680 20 10 ([Drawing.Color]::FromArgb(125,170,255)) $true | Out-Null
$hash = New-Object Windows.Forms.TextBox
$hash.Location = New-Object Drawing.Point(22,39)
$hash.Size = New-Object Drawing.Size(680,35)
$hash.ReadOnly = $true
$hash.BackColor = [Drawing.Color]::FromArgb(8,14,25)
$hash.ForeColor = [Drawing.Color]::FromArgb(214,226,244)
$hash.BorderStyle = "FixedSingle"
$hash.Font = New-Object Drawing.Font("Consolas",9)
$outCard.Controls.Add($hash)
$copy = Button $outCard "COPIER LE HASH" 22 80 220 30 ([Drawing.Color]::FromArgb(22,101,52))
$copy.Enabled = $false
$status = Label $form "En attente du mot de passe." 25 596 720 22 9 ([Drawing.Color]::FromArgb(170,185,205))

$generate.Add_Click({
    $plain = $pass.Text
    if ([string]::IsNullOrWhiteSpace($plain) -or $plain.Length -lt 12) {
        $status.Text = "Erreur : le mot de passe doit contenir au moins 12 caractères."
        $status.ForeColor = [Drawing.Color]::Salmon
        return
    }
    $node = Get-Command node.exe -ErrorAction SilentlyContinue
    if (-not $node) {
        $status.Text = "Node.js est introuvable. Installe Node.js LTS puis relance cet outil."
        $status.ForeColor = [Drawing.Color]::Salmon
        return
    }
    $generate.Enabled = $false
    $generate.Text = "GÉNÉRATION EN COURS..."
    $status.Text = "Calcul cryptographique en cours sur cet ordinateur..."
    $status.ForeColor = [Drawing.Color]::LightSkyBlue
    $hash.Clear()
    $copy.Enabled = $false
    [Windows.Forms.Application]::DoEvents()
    try {
        $js = "const{randomBytes,scryptSync}=require('node:crypto');let p='';process.stdin.setEncoding('utf8');process.stdin.on('data',c=>p+=c);process.stdin.on('end',()=>{const s=randomBytes(16).toString('hex');const h=scryptSync(p,s,64).toString('hex');process.stdout.write(s+':'+h);p='';});"
        $psi = New-Object Diagnostics.ProcessStartInfo
        $psi.FileName = $node.Source
        $psi.Arguments = '-e "' + $js + '"'
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true
        $psi.RedirectStandardInput = $true
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $proc = New-Object Diagnostics.Process
        $proc.StartInfo = $psi
        [void]$proc.Start()
        $proc.StandardInput.Write($plain)
        $proc.StandardInput.Close()
        $result = $proc.StandardOutput.ReadToEnd()
        $err = $proc.StandardError.ReadToEnd()
        $proc.WaitForExit()
        if ($proc.ExitCode -ne 0 -or $result -notmatch '^[a-fA-F0-9]{32}:[a-fA-F0-9]{128}$') {
            throw "Node.js n'a pas pu créer le hash. $err"
        }
        $hash.Text = $result
        $copy.Enabled = $true
        $status.Text = "Hash généré ! Clique sur COPIER LE HASH, puis colle-le dans Render."
        $status.ForeColor = [Drawing.Color]::LightGreen
    } catch {
        $status.Text = "Erreur : " + $_.Exception.Message
        $status.ForeColor = [Drawing.Color]::Salmon
    } finally {
        $plain = $null
        $pass.Clear()
        $generate.Enabled = $true
        $generate.Text = "GÉNÉRER LE HASH"
    }
})
$copy.Add_Click({
    if ($hash.Text) {
        [Windows.Forms.Clipboard]::SetText($hash.Text)
        $status.Text = "Hash copié. Render > Environment > ADMIN_PASSWORD_HASH."
        $status.ForeColor = [Drawing.Color]::LightGreen
    }
})
[void]$form.ShowDialog()
