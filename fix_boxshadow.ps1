$files = @(
    "e:\Qased\lib\features\auth\auth_screen.dart",
    "e:\Qased\lib\features\create_poem\create_poem_screen.dart",
    "e:\Qased\lib\features\home\home_screen.dart",
    "e:\Qased\lib\features\home\widgets\poem_card.dart"
)

foreach ($file in $files) {
    $content = Get-Content $file -Raw
    $content = $content -replace 'boxShadow: AppColors\.cardShadow,', 'boxShadow: [AppColors.cardShadow],'
    $content = $content -replace 'boxShadow: AppColors\.goldShadow,', 'boxShadow: [AppColors.goldShadow],'
    Set-Content -Path $file -Value $content -NoNewline
    Write-Host "Fixed: $file"
}
Write-Host "Done!"