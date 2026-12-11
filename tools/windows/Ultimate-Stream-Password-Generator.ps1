# Ultimate Stream - Secure Password Generator for Windows 11
# Generates passwords locally with the Windows cryptographic random number generator.
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Security
[Windows.Forms.Application]::EnableVisualStyles()

$script:Accent = [Drawing.Color]::FromArgb(70,120,255)
$script:Muted = [Drawing.Color]::FromArgb(153,169,193)
$script:Surface = [Drawing.Color]::FromArgb(21,30,48)
$script:Field = [Drawing.Color]::FromArgb(11,18,32)
$script:White = [Drawing.Color]::FromArgb(242,246,255)
$script:Random = [Security.Cryptography.RandomNumberGenerator]::Create()

$form = New-Object Windows.Forms.Form
$form.Text = "Ultimate Stream | Password Generator"
$form.Size = New-Object Drawing.Size(760,720)
$form.MinimumSize = New-Object Drawing.Size(760,690)
$form.MaximumSize = New-Object Drawing.Size(760,690)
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
    $c.TextAlign = [Drawing.ContentAlignment]::MiddleCenter; $c.UseCompatibleTextRendering = $true
    $parent.Controls.Add($c); return $c
}
function Add-Choice([string]$text,[int]$x,[int]$y,[bool]$checked) {
    $c = New-Object Windows.Forms.CheckBox
    $c.Text = $text; $c.Location = New-Object Drawing.Point($x,$y); $c.Size = New-Object Drawing.Size(300,28)
    $c.Checked = $checked; $c.ForeColor = $script:White; $c.BackColor = $script:Surface
    $c.Cursor = [Windows.Forms.Cursors]::Hand; $form.Controls.Add($c); return $c
}
function Get-CryptoIndex([int]$max) {
    # Rejection sampling avoids modulo bias.
    $limit = [int]([Math]::Floor(256 / $max) * $max)
    $bytes = New-Object byte[] 1
    do { $script:Random.GetBytes($bytes) } while ([int]$bytes[0] -ge $limit)
    return ([int]$bytes[0] % $max)
}
function New-SecurePassword([int]$length,[string[]]$sets) {
    $chars = New-Object 'System.Collections.Generic.List[char]'
    $pool = ""
    foreach ($set in $sets) {
        $pool += $set
        [void]$chars.Add($set[(Get-CryptoIndex $set.Length)])
    }
    while ($chars.Count -lt $length) { [void]$chars.Add($pool[(Get-CryptoIndex $pool.Length)]) }
    for ($i = $chars.Count - 1; $i -gt 0; $i--) {
        $j = Get-CryptoIndex ($i + 1)
        $tmp = $chars[$i]; $chars[$i] = $chars[$j]; $chars[$j] = $tmp
    }
    return -join $chars.ToArray()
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
$header.Location = New-Object Drawing.Point(22,18); $header.Size = New-Object Drawing.Size(700,116)
$header.BackColor = [Drawing.Color]::FromArgb(18,29,50); $form.Controls.Add($header)
$logo = New-Object Windows.Forms.Panel
$logo.Location = New-Object Drawing.Point(20,20); $logo.Size = New-Object Drawing.Size(52,52)
$logo.BackColor = [Drawing.Color]::FromArgb(48,93,220); $header.Controls.Add($logo)
$logoText = Add-Label $logo "US" 0 12 52 28 17 ([Drawing.Color]::White) $true
$logoText.TextAlign = [Drawing.ContentAlignment]::MiddleCenter
Add-Label $header "ULTIMATE STREAM" 88 18 500 28 19 $script:White $true | Out-Null
Add-Label $header "PASSWORD GENERATOR  /  WINDOWS 11" 90 49 500 18 8 ([Drawing.Color]::FromArgb(130,158,201)) $true | Out-Null
Add-Label $header "Créez un mot de passe fort en quelques secondes." 20 82 650 22 11 $script:White | Out-Null

$card = New-Object Windows.Forms.Panel
$card.Location = New-Object Drawing.Point(22,150); $card.Size = New-Object Drawing.Size(700,330)
$card.BackColor = $script:Surface; $form.Controls.Add($card)
Add-Label $card "PARAMÈTRES DU MOT DE PASSE" 22 16 650 22 10 ([Drawing.Color]::FromArgb(126,165,255)) $true | Out-Null
Add-Label $card "Longueur" 24 52 120 22 9 $script:Muted $true | Out-Null
$length = New-Object Windows.Forms.NumericUpDown
$length.Location = New-Object Drawing.Point(24,78); $length.Size = New-Object Drawing.Size(150,34)
$length.Minimum = 8; $length.Maximum = 64; $length.Value = 20
$length.BackColor = $script:Field; $length.ForeColor = $script:White
$length.Font = New-Object Drawing.Font("Segoe UI",11)
$card.Controls.Add($length)
Add-Label $card "Types de caractères à inclure" 220 52 430 22 9 $script:Muted $true | Out-Null
$upper = New-Object Windows.Forms.CheckBox
$upper.Text = "Lettres majuscules (A–Z)"; $upper.Location = New-Object Drawing.Point(220,78); $upper.Size = New-Object Drawing.Size(220,28); $upper.Checked = $true
$lower = New-Object Windows.Forms.CheckBox
$lower.Text = "Lettres minuscules (a–z)"; $lower.Location = New-Object Drawing.Point(220,111); $lower.Size = New-Object Drawing.Size(220,28); $lower.Checked = $true
$digits = New-Object Windows.Forms.CheckBox
$digits.Text = "Chiffres (0–9)"; $digits.Location = New-Object Drawing.Point(450,78); $digits.Size = New-Object Drawing.Size(200,28); $digits.Checked = $true
$symbols = New-Object Windows.Forms.CheckBox
$symbols.Text = "Symboles (!@#...)"; $symbols.Location = New-Object Drawing.Point(450,111); $symbols.Size = New-Object Drawing.Size(200,28); $symbols.Checked = $true
foreach ($c in @($upper,$lower,$digits,$symbols)) { $c.ForeColor = $script:White; $c.BackColor = $script:Surface; $c.Cursor = [Windows.Forms.Cursors]::Hand; $card.Controls.Add($c) }
Add-Label $card "Chaque catégorie sélectionnée sera présente dans le mot de passe." 24 160 640 20 8 ([Drawing.Color]::FromArgb(132,149,174)) | Out-Null
$generate = Add-Button $card "GÉNÉRER UN MOT DE PASSE" 24 205 652 48 $script:Accent

$out = New-Object Windows.Forms.Panel
$out.Location = New-Object Drawing.Point(22,496); $out.Size = New-Object Drawing.Size(700,112)
$out.BackColor = $script:Surface; $form.Controls.Add($out)
Add-Label $out "VOTRE MOT DE PASSE" 22 12 650 18 9 ([Drawing.Color]::FromArgb(126,165,255)) $true | Out-Null
$result = New-Object Windows.Forms.TextBox
$result.Location = New-Object Drawing.Point(22,37); $result.Size = New-Object Drawing.Size(652,34)
$result.ReadOnly = $true; $result.BackColor = $script:Field; $result.ForeColor = $script:White
$result.Font = New-Object Drawing.Font("Consolas",12); $result.BorderStyle = [Windows.Forms.BorderStyle]::FixedSingle
$out.Controls.Add($result)
$copy = Add-Button $form "COPIER" 22 620 210 38 ([Drawing.Color]::FromArgb(28,112,77))
$copy.Enabled = $false
$clear = Add-Button $form "EFFACER" 242 620 150 38 ([Drawing.Color]::FromArgb(49,61,82))
$statusDot = New-Object Windows.Forms.Panel
$statusDot.Location = New-Object Drawing.Point(25,669); $statusDot.Size = New-Object Drawing.Size(9,9); $statusDot.BackColor = $script:Accent
$form.Controls.Add($statusDot)
$status = Add-Label $form "Prêt. La génération est effectuée uniquement sur cet ordinateur." 43 662 660 24 8 $script:Muted

$generate.Add_Click({
    $sets = @()
    if ($upper.Checked) { $sets += "ABCDEFGHJKLMNPQRSTUVWXYZ" }
    if ($lower.Checked) { $sets += "abcdefghijkmnopqrstuvwxyz" }
    if ($digits.Checked) { $sets += "23456789" }
    if ($symbols.Checked) { $sets += "!@#$%&*+-=?_" }
    if ($sets.Count -eq 0) { Set-Status "Sélectionnez au moins un type de caractères." "error"; return }
    if ([int]$length.Value -lt $sets.Count) { Set-Status "Augmentez la longueur pour inclure chaque catégorie choisie." "error"; return }
    try {
        $result.Text = New-SecurePassword ([int]$length.Value) $sets
        $copy.Enabled = $true
        Set-Status "Mot de passe créé. Il n'a pas été enregistré." "success"
    } catch { Set-Status ("Erreur pendant la génération : " + $_.Exception.Message) "error" }
})
$copy.Add_Click({
    if (-not [string]::IsNullOrWhiteSpace($result.Text)) {
        [Windows.Forms.Clipboard]::SetText($result.Text)
        Set-Status "Mot de passe copié dans le presse-papiers." "success"
    }
})
$clear.Add_Click({ $result.Clear(); $copy.Enabled = $false; Set-Status "Mot de passe effacé." "info" })
$form.Add_FormClosed({ $script:Random.Dispose() })
[void]$form.ShowDialog()
