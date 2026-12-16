$file = ".\src\App.jsx"
$backup = ".\src\App.jsx.backup-" + (Get-Date -Format "yyyyMMdd-HHmmss")
Copy-Item $file $backup

$content = Get-Content $file -Raw

if ($content.Contains("REAL-TIME FRIEND REQUEST UPDATES")) {
    Write-Host "Realtime code already exists. No changes made." -ForegroundColor Yellow
}
else {
    $marker = "  async function handleAuth(event) {"

    $realtimeCode = @"
  // REAL-TIME FRIEND REQUEST UPDATES
  useEffect(() => {
    if (!session?.user?.id) return;
    const userId = session.user.id;

    const channel = supabase
      .channel(`friend-requests-`${userId})
      .on("postgres_changes", {
        event: "*",
        schema: "public",
        table: "friend_requests"
      }, () => loadAppData())
      .subscribe();

    return () => { supabase.removeChannel(channel); };
  }, [session?.user?.id]);

  // REAL-TIME CHAT MESSAGE UPDATES
  useEffect(() => {
    if (!session?.user?.id || !activeFriend?.id) return;
    const userId = session.user.id;
    const friendId = activeFriend.id;

    const channel = supabase
      .channel(`messages-`${userId}-`${friendId})
      .on("postgres_changes", {
        event: "*",
        schema: "public",
        table: "messages"
      }, () => loadMessages())
      .subscribe();

    return () => { supabase.removeChannel(channel); };
  }, [session?.user?.id, activeFriend?.id]);

"@

    if (-not $content.Contains($marker)) {
        Write-Host "Insertion point not found. Original file unchanged." -ForegroundColor Red
    }
    else {
        $content = $content.Replace($marker, $realtimeCode + $marker)
        Set-Content $file $content -Encoding UTF8
        Write-Host "Realtime code inserted successfully!" -ForegroundColor Green
        Write-Host "Backup: $backup"
    }
}
