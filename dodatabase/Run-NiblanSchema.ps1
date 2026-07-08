<#
.SYNOPSIS
    ينشئ قاعدة بيانات NIBLAN بالكامل (29 schema، 139 جدول) على PostgreSQL 16+.

.DESCRIPTION
    يشغّل NIBLAN_Database_Schema.sql عبر psql.exe داخل معاملة واحدة (transaction).
    لو أي جزء فشل، السكربت كله بيتلغي تلقائيًا (rollback) — قاعدة البيانات
    إما تتبني كاملة أو تفضل زي ما هي، مفيش حالة نصف-متكوّنة.

.PARAMETER PgHost
    عنوان سيرفر PostgreSQL (افتراضي: localhost)

.PARAMETER Port
    البورت (افتراضي: 5432)

.PARAMETER Database
    اسم قاعدة البيانات (افتراضي: niblan)

.PARAMETER Username
    اسم مستخدم PostgreSQL (افتراضي: postgres)

.PARAMETER CreateDatabase
    لو موجود، السكربت هيحاول ينشئ قاعدة البيانات نفسها الأول لو مش موجودة

.EXAMPLE
    .\Run-NiblanSchema.ps1
    .\Run-NiblanSchema.ps1 -PgHost "localhost" -Database "niblan_dev" -Username "postgres" -CreateDatabase
#>

[CmdletBinding()]
param(
    [string]$PgHost = "localhost",
    [int]$Port = 5432,
    [string]$Database = "niblan",
    [string]$Username = "postgres",
    [switch]$CreateDatabase,
    [string]$SqlFile = "$PSScriptRoot\NIBLAN_Database_Schema.sql"
)

$ErrorActionPreference = "Stop"

function Write-Step($msg) {
    Write-Host ""
    Write-Host "==> $msg" -ForegroundColor Cyan
}

function Write-Ok($msg) {
    Write-Host "    ✓ $msg" -ForegroundColor Green
}

function Write-Fail($msg) {
    Write-Host "    ✗ $msg" -ForegroundColor Red
}

# ---------------------------------------------------------------------
# 1) التحقق من وجود psql في الـ PATH
# ---------------------------------------------------------------------
Write-Step "التحقق من توفر psql"
$psql = Get-Command psql -ErrorAction SilentlyContinue
if (-not $psql) {
    Write-Fail "psql مش موجود في PATH."
    Write-Host "    نزّل PostgreSQL Client Tools من:" -ForegroundColor Yellow
    Write-Host "    https://www.postgresql.org/download/windows/" -ForegroundColor Yellow
    Write-Host "    أو لو عندك PostgreSQL متثبت بالفعل، ضيف مسار bin (عادة" -ForegroundColor Yellow
    Write-Host "    C:\Program Files\PostgreSQL\16\bin) لمتغير PATH." -ForegroundColor Yellow
    exit 1
}
Write-Ok "psql موجود: $($psql.Source)"

# ---------------------------------------------------------------------
# 2) التحقق من وجود ملف الـ SQL
# ---------------------------------------------------------------------
Write-Step "التحقق من ملف SQL"
if (-not (Test-Path $SqlFile)) {
    Write-Fail "الملف مش موجود: $SqlFile"
    exit 1
}
Write-Ok "الملف موجود: $SqlFile"

# ---------------------------------------------------------------------
# 3) كلمة السر — إدخال آمن (مش هتتخزن كنص واضح، ومش هتتطبع في الـ console)
# ---------------------------------------------------------------------
Write-Step "بيانات الاتصال"
$SecurePassword = Read-Host "كلمة سر مستخدم PostgreSQL ($Username)" -AsSecureString
$BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecurePassword)
$PlainPassword = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($BSTR)
[System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($BSTR)
$env:PGPASSWORD = $PlainPassword

# ---------------------------------------------------------------------
# 4) إنشاء قاعدة البيانات لو مطلوب (-CreateDatabase)
# ---------------------------------------------------------------------
if ($CreateDatabase) {
    Write-Step "التحقق من قاعدة البيانات '$Database' / إنشاؤها لو مش موجودة"
    $checkDbSql = "SELECT 1 FROM pg_database WHERE datname = '$Database';"
    $exists = & psql -h $PgHost -p $Port -U $Username -d postgres -tAc $checkDbSql 2>&1

    if ($LASTEXITCODE -ne 0) {
        Write-Fail "فشل الاتصال بسيرفر PostgreSQL. تحقق من الـ host/port/username/password."
        Write-Host $exists -ForegroundColor Red
        $env:PGPASSWORD = $null
        exit 1
    }

    if ($exists -match "1") {
        Write-Ok "قاعدة البيانات '$Database' موجودة بالفعل."
    } else {
        & psql -h $PgHost -p $Port -U $Username -d postgres -c "CREATE DATABASE $Database;" | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Ok "تم إنشاء قاعدة البيانات '$Database'."
        } else {
            Write-Fail "فشل إنشاء قاعدة البيانات '$Database'."
            $env:PGPASSWORD = $null
            exit 1
        }
    }
}

# ---------------------------------------------------------------------
# 5) تشغيل السكربت كامل داخل معاملة واحدة (-1 = single transaction)
#    و ON_ERROR_STOP=1 يوقف فورًا عند أول خطأ
# ---------------------------------------------------------------------
Write-Step "تشغيل NIBLAN_Database_Schema.sql على '$Database' (29 schema / 139 جدول)"

$psqlArgs = @(
    "-h", $PgHost,
    "-p", $Port,
    "-U", $Username,
    "-d", $Database,
    "-v", "ON_ERROR_STOP=1",
    "-1",
    "-f", $SqlFile
)

& psql @psqlArgs
$exitCode = $LASTEXITCODE

$env:PGPASSWORD = $null

if ($exitCode -eq 0) {
    Write-Step "تم بنجاح ✅"
    Write-Ok "29 schema + 139 جدول + 180 foreign key + 122 index + 116 trigger."
    Write-Ok "شغّل الأمر ده للتأكد: psql -h $PgHost -U $Username -d $Database -c `"\dn`""
} else {
    Write-Step "فشل التنفيذ ❌"
    Write-Fail "السكربت اتلغى بالكامل (transaction rollback) — قاعدة البيانات لسه فاضية زي ما كانت."
    Write-Host "    راجع رسالة الخطأ فوق لمعرفة السطر اللي فشل." -ForegroundColor Yellow
    exit $exitCode
}
