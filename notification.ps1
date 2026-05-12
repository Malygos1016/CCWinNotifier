$ErrorActionPreference='SilentlyContinue'
[Console]::InputEncoding=[Text.Encoding]::UTF8
$d=[Console]::In.ReadToEnd()|ConvertFrom-Json
$m=if($d.message){$d.message}else{'需要你的输入'}
if($m -match 'waiting for your input|idle|is idle'){exit 0}
$mEsc=[System.Security.SecurityElement]::Escape($m)
[Windows.UI.Notifications.ToastNotificationManager,Windows.UI.Notifications,ContentType=WindowsRuntime]|Out-Null
[Windows.Data.Xml.Dom.XmlDocument,Windows.Data.Xml.Dom.XmlDocument,ContentType=WindowsRuntime]|Out-Null
$appId='{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
$xml='<toast><visual><binding template="ToastGeneric"><text>Claude Code 需要你批准</text><text>__MSG__</text></binding></visual></toast>'.Replace('__MSG__',$mEsc)
$doc=[Windows.Data.Xml.Dom.XmlDocument]::new()
$doc.LoadXml($xml)
[Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId).Show([Windows.UI.Notifications.ToastNotification]::new($doc))