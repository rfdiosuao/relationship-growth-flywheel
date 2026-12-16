# Called only after explicit approval of one exact draft.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName UIAutomationClient
$data = [Console]::In.ReadToEnd() | ConvertFrom-Json
if (!$data.name -or !$data.body -or !$data.last) {throw 'Missing approval data'}
$ids = @(Get-Process Weixin | Select-Object -ExpandProperty Id)
function Find-Chat {
    $root = [Windows.Automation.AutomationElement]::RootElement
    $all = [Windows.Automation.Condition]::TrueCondition
    foreach ($win in $root.FindAll([Windows.Automation.TreeScope]::Children,$all)) {
        $w = $win.Current
        if ($w.ProcessId -notin $ids -or $w.ClassName -notin 'mmui::MainWindow','mmui::ChatSingleWindow' -or $w.IsOffscreen) {continue}
        $title=$null
        $single=$false
        $box=$null
        $button=$null
        $list=$null
        foreach ($el in $win.FindAll([Windows.Automation.TreeScope]::Descendants,$all)) {
            $c=$el.Current
            if ($c.IsOffscreen) {continue}
            if ($c.AutomationId -like '*.current_chat_name_label') {$title=$el}
            if ($c.ClassName -eq 'mmui::ChatTitleBarChatSingleView') {$single=$true}
            if ($c.AutomationId -eq 'chat_message_list') {$list=$el}
            if ($c.AutomationId -eq 'chat_input_field') {$box=$el}
            if ($c.ClassName -eq 'mmui::XOutlineButton' -and $c.Name -ceq '发送') {$button=$el}
        }
        if (!$single -or !$title -or $title.Current.Name -cne $data.name) {continue}
        if (!$box -or !$list -or !$button -or $box.Current.Name -cne $data.name) {throw 'Unverified controls'}
        $last=$null
        foreach ($el in $list.FindAll([Windows.Automation.TreeScope]::Descendants,$all)) {
            $c=$el.Current
            if (!$c.IsOffscreen -and $c.ClassName -match '^mmui::Chat.+ItemView$') {$last=$c}
        }
        if (!$last -or $last.ClassName -ne 'mmui::ChatTextItemView' -or $last.Name -cne $data.last) {throw 'Scroll to latest message and verify the chat'}
        [pscustomobject]@{Handle=$w.NativeWindowHandle;Title=$title;Box=$box.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern);Button=$button}
    }
}
function Get-VerifiedChat {
    $found=@(Find-Chat)
    if ($found.Count -ne 1) {throw 'Open exactly one matching chat'}
    return $found[0]
}
$first=Get-VerifiedChat
if ($first.Box.Current.Value -ne '' -or $first.Box.Current.IsReadOnly) {throw 'Input field not empty or read only'}
$first.Box.SetValue($data.body)
$final=Get-VerifiedChat
if ($first.Handle -ne $final.Handle -or !$final.Button.Current.IsEnabled -or $final.Box.Current.Value -cne $data.body -or $final.Title.Current.Name -cne $data.name) {throw 'Content or target changed'}
$final.Button.GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke()
