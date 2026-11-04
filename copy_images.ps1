# ============================================================
# FreshCart - Copy ALL Images to NetBeans Project
# Buka PowerShell → Paste semua ni → Enter
# ============================================================

$src = "C:\Users\60113\.gemini\antigravity\brain\9c962b4a-15ce-4faa-8882-122ae3e9970f"
$dst = "C:\Users\60113\OneDrive\Documents\NetBeansProjects\GroceryEnterpriseApp\web\img"

$files = @{
    # Category images (fallback)
    "hero_banner_1779289795847.png"           = "hero_banner.png"
    "product_vegetables_1779289903025.png"    = "product_vegetables.png"
    "product_fruits_1779289920780.png"        = "product_fruits.png"
    "product_meat_1779289937399.png"          = "product_meat.png"
    "product_dairy_1779289951162.png"         = "product_dairy.png"
    "product_seafood_1779289975194.png"       = "product_seafood.png"
    "product_bakery_1779289989398.png"        = "product_bakery.png"
    "product_beverages_1779290002926.png"     = "product_beverages.png"
    # Specific product images
    "prod_red_apple_1779293919953.png"        = "prod_red_apple.png"
    "prod_banana_1779293934290.png"           = "prod_banana.png"
    "prod_broccoli_1779293952554.png"         = "prod_broccoli.png"
    "prod_chicken_breast_1779293967221.png"   = "prod_chicken_breast.png"
    "prod_salmon_1779293990352.png"           = "prod_salmon.png"
    "prod_milk_1779294008461.png"             = "prod_milk.png"
    "prod_eggs_1779294028269.png"             = "prod_eggs.png"
    "prod_bread_1779294046607.png"            = "prod_bread.png"
}

Write-Host "`n🚀 FreshCart - Copying Images..." -ForegroundColor Cyan
$ok = 0; $fail = 0

foreach ($f in $files.GetEnumerator()) {
    $from = Join-Path $src $f.Key
    $to   = Join-Path $dst $f.Value
    if (Test-Path $from) {
        Copy-Item $from $to -Force
        Write-Host "  ✅ $($f.Value)" -ForegroundColor Green
        $ok++
    } else {
        Write-Host "  ⚠️  Not found: $($f.Key)" -ForegroundColor Yellow
        $fail++
    }
}

Write-Host "`n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor DarkGray
Write-Host "✅ Copied: $ok  |  ⚠️ Skipped: $fail" -ForegroundColor Cyan
Write-Host "📁 Destination: $dst" -ForegroundColor DarkGray
Write-Host "`n🎉 Done! Now Clean & Build in NetBeans.`n" -ForegroundColor Green
