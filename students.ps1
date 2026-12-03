# ============================================================
#  班级工作完成情况统计（32 位同学）
#  左键点击方格 = 标记完成（变绿），再点一次取消
#  右键点击方格 = 修改该同学姓名
#  数据会自动保存到同目录下的 students_data.json
# ============================================================

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName Microsoft.VisualBasic

$DataFile = Join-Path $PSScriptRoot "students_data.json"

# ---------- 数据初始化 ----------
$script:names = @(1..32 | ForEach-Object { "同学$_" })
$script:done  = @($false) * 32

if (Test-Path $DataFile) {
    try {
        $d = Get-Content $DataFile -Raw | ConvertFrom-Json
        if ($d.names) { $script:names = @($d.names) }
        if ($d.done)  { $script:done  = @($d.done) }
    } catch { }
}

while ($script:names.Count -lt 32) { $script:names += "同学" + ($script:names.Count + 1) }
while ($script:done.Count  -lt 32) { $script:done  += $false }
if ($script:names.Count -gt 32) { $script:names = $script:names[0..31] }
if ($script:done.Count  -gt 32) { $script:done  = $script:done[0..31] }

$ColorDone = [System.Drawing.Color]::FromArgb(126, 200, 126)   # 已完成：绿色
$ColorTodo = [System.Drawing.Color]::FromArgb(248, 248, 248)   # 未完成：浅灰
$ColorBorder = [System.Drawing.Color]::FromArgb(200, 200, 200)

$script:buttons = @()

# ---------- 功能函数 ----------
function Save-Data {
    $obj = [pscustomobject]@{ names = @($script:names); done = @($script:done) }
    $obj | ConvertTo-Json | Set-Content -Path $DataFile -Encoding UTF8
}

function Update-Count {
    $c = 0
    foreach ($v in $script:done) { if ($v) { $c++ } }
    $lblCount.Text = "已完成：$c / 32"
}

function Set-Done([int]$i, [bool]$val) {
    $script:done[$i] = $val
    $b = $script:buttons[$i]
    if ($val) {
        $b.BackColor = $ColorDone
        $b.Text = "✓ " + $script:names[$i]
    } else {
        $b.BackColor = $ColorTodo
        $b.Text = $script:names[$i]
    }
    Update-Count
    Save-Data
}

function Rename-Student([int]$i) {
    $new = [Microsoft.VisualBasic.Interaction]::InputBox("请输入第 $($i + 1) 位同学的姓名：", "修改姓名", $script:names[$i])
    if ($new -ne "" -and $new -ne $null) {
        $script:names[$i] = $new.Trim()
        $b = $script:buttons[$i]
        if ($script:done[$i]) { $b.Text = "✓ " + $script:names[$i] } else { $b.Text = $script:names[$i] }
        Save-Data
    }
}

# ---------- 主窗口 ----------
$form = New-Object System.Windows.Forms.Form
$form.Text = "班级工作完成情况统计"
$form.StartPosition = "CenterScreen"
$form.ClientSize = New-Object System.Drawing.Size(960, 560)
$form.Font = New-Object System.Drawing.Font("Microsoft YaHei", 10)

# 顶部提示
$lblTip = New-Object System.Windows.Forms.Label
$lblTip.Text = "左键点击方格 = 标记完成（绿色）；右键点击 = 修改姓名"
$lblTip.AutoSize = $true
$lblTip.Padding = New-Object System.Windows.Forms.Padding(8, 6, 8, 6)
$lblTip.ForeColor = [System.Drawing.Color]::FromArgb(90, 90, 90)
$lblTip.Dock = [System.Windows.Forms.DockStyle]::Top
$form.Controls.Add($lblTip)

# 底部操作栏
$pnlBottom = New-Object System.Windows.Forms.Panel
$pnlBottom.Height = 60
$pnlBottom.Dock = [System.Windows.Forms.DockStyle]::Bottom
$form.Controls.Add($pnlBottom)

$lblCount = New-Object System.Windows.Forms.Label
$lblCount.Text = "已完成：0 / 32"
$lblCount.AutoSize = $true
$lblCount.Font = New-Object System.Drawing.Font("Microsoft YaHei", 13, [System.Drawing.FontStyle]::Bold)
$lblCount.Location = New-Object System.Drawing.Point(14, 18)
$pnlBottom.Controls.Add($lblCount)

$btnCopy = New-Object System.Windows.Forms.Button
$btnCopy.Text = "复制已完成名单"
$btnCopy.Size = New-Object System.Drawing.Size(150, 38)
$btnCopy.Location = New-Object System.Drawing.Point(630, 12)
$btnCopy.Anchor = [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Right
$pnlBottom.Controls.Add($btnCopy)

$btnReset = New-Object System.Windows.Forms.Button
$btnReset.Text = "全部重置"
$btnReset.Size = New-Object System.Drawing.Size(120, 38)
$btnReset.Location = New-Object System.Drawing.Point(795, 12)
$btnReset.Anchor = [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Right
$pnlBottom.Controls.Add($btnReset)

# 方格区域（8 列 x 4 行 = 32）
$table = New-Object System.Windows.Forms.TableLayoutPanel
$table.ColumnCount = 8
$table.RowCount = 4
$table.Dock = [System.Windows.Forms.DockStyle]::Fill
$table.Padding = New-Object System.Windows.Forms.Padding(8)
$form.Controls.Add($table)

for ($c = 0; $c -lt 8; $c++) {
    $cs = New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 12.5)
    $table.ColumnStyles.Add($cs) | Out-Null
}
for ($r = 0; $r -lt 4; $r++) {
    $rs = New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Percent, 25)
    $table.RowStyles.Add($rs) | Out-Null
}

for ($i = 0; $i -lt 32; $i++) {
    $b = New-Object System.Windows.Forms.Button
    $b.Dock = [System.Windows.Forms.DockStyle]::Fill
    $b.Margin = New-Object System.Windows.Forms.Padding(4)
    $b.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $b.FlatAppearance.BorderColor = $ColorBorder
    $b.FlatAppearance.BorderSize = 1
    $b.Font = New-Object System.Drawing.Font("Microsoft YaHei", 12)
    $b.UseVisualStyleBackColor = $false
    $b.Tag = $i
    $b.Cursor = [System.Windows.Forms.Cursors]::Hand
    if ($script:done[$i]) {
        $b.BackColor = $ColorDone
        $b.Text = "✓ " + $script:names[$i]
    } else {
        $b.BackColor = $ColorTodo
        $b.Text = $script:names[$i]
    }

    $b.Add_Click({
        $idx = [int]$this.Tag
        Set-Done $idx (-not $script:done[$idx])
    })
    $b.Add_MouseUp({
        param($s, $e)
        if ($e.Button -eq [System.Windows.Forms.MouseButtons]::Right) {
            Rename-Student ([int]$this.Tag)
        }
    })

    $script:buttons += $b
    $col = $i % 8
    $row = [int][math]::Floor($i / 8)
    $table.Controls.Add($b, $col, $row)
}

$btnReset.Add_Click({
    for ($i = 0; $i -lt 32; $i++) { Set-Done $i $false }
})

$btnCopy.Add_Click({
    $list = @()
    for ($i = 0; $i -lt 32; $i++) { if ($script:done[$i]) { $list += $script:names[$i] } }
    if ($list.Count -gt 0) {
        [System.Windows.Forms.Clipboard]::SetText(($list -join "、"))
        [System.Windows.Forms.MessageBox]::Show("已复制完成名单（$($list.Count) 人）：`n$($list -join "、")", "提示")
    } else {
        [System.Windows.Forms.MessageBox]::Show("还没有标记完成的学生", "提示")
    }
})

Update-Count

$form.Add_Shown({ $form.Activate() })
[void]$form.ShowDialog()
