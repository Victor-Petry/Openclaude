# ============================================
# OpenClaude Launcher com Verificacao de Preco
# Modelo: qwen/qwen3.6-plus:free (OpenRouter)
# ============================================

$MODEL_ID = "qwen/qwen3.6-plus:free"
$API_URL = "https://openrouter.ai/api/v1/models"

Clear-Host
Write-Host ""
Write-Host "  ========================================" -ForegroundColor Cyan
Write-Host "       OPENCLAUDE - Launcher" -ForegroundColor Cyan
Write-Host "  ========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Modelo: $MODEL_ID" -ForegroundColor DarkGray
Write-Host "  Verificando se o modelo continua gratuito..." -ForegroundColor Yellow
Write-Host ""

$modeloGratuito = $true
$erroVerificacao = $false

try {
    $response = Invoke-RestMethod -Uri $API_URL -Method Get -TimeoutSec 10
    $model = $response.data | Where-Object { $_.id -eq $MODEL_ID }

    if ($null -eq $model) {
        # Modelo nao encontrado - pode ter sido removido ou renomeado
        Write-Host "  [!] ATENCAO: O modelo '$MODEL_ID' nao foi encontrado no OpenRouter!" -ForegroundColor Red
        Write-Host "  Ele pode ter sido removido, renomeado ou descontinuado." -ForegroundColor Red
        Write-Host ""

        # Mostrar modelos qwen free disponiveis
        $freeQwen = $response.data | Where-Object { $_.id -match "qwen" -and $_.id -match "free" }
        if ($freeQwen) {
            Write-Host "  Modelos Qwen gratuitos disponiveis:" -ForegroundColor Yellow
            foreach ($m in $freeQwen) {
                Write-Host "    - $($m.id)" -ForegroundColor Green
            }
            Write-Host ""
        }

        $escolha = Read-Host "  Deseja continuar mesmo assim? (S/N)"
        if ($escolha -notmatch "^[Ss]$") {
            Write-Host ""
            Write-Host "  Cancelado pelo usuario." -ForegroundColor Red
            Start-Sleep -Seconds 2
            exit
        }
    }
    else {
        $promptPrice = [double]$model.pricing.prompt
        $completionPrice = [double]$model.pricing.completion

        if ($promptPrice -gt 0 -or $completionPrice -gt 0) {
            $modeloGratuito = $false

            Write-Host "  ============================================" -ForegroundColor Red
            Write-Host "  [!!!] ESSE MODELO SE TORNOU PAGO! [!!!]" -ForegroundColor Red
            Write-Host "  ============================================" -ForegroundColor Red
            Write-Host ""
            Write-Host "  Modelo:     $MODEL_ID" -ForegroundColor Yellow
            Write-Host "  Input:      `$$($promptPrice * 1000000)/1M tokens" -ForegroundColor Yellow
            Write-Host "  Output:     `$$($completionPrice * 1000000)/1M tokens" -ForegroundColor Yellow
            Write-Host ""

            # Mostrar alternativas gratuitas
            $freeModels = $response.data | Where-Object { $_.id -match "qwen" -and [double]$_.pricing.prompt -eq 0 -and [double]$_.pricing.completion -eq 0 }
            if ($freeModels) {
                Write-Host "  Alternativas gratuitas disponiveis:" -ForegroundColor Green
                foreach ($m in $freeModels) {
                    Write-Host "    - $($m.id)" -ForegroundColor Green
                }
                Write-Host ""
            } else {
                Write-Host "  Nenhum modelo Qwen gratuito disponivel no momento." -ForegroundColor DarkGray
                Write-Host ""
            }

            $escolha = Read-Host "  Deseja continuar mesmo assim? (S/N)"
            if ($escolha -notmatch "^[Ss]$") {
                Write-Host ""
                Write-Host "  Cancelado pelo usuario." -ForegroundColor Red
                Start-Sleep -Seconds 2
                exit
            }
        }
        else {
            Write-Host "  [OK] Modelo GRATUITO confirmado!" -ForegroundColor Green
            Write-Host "  Input: GRATIS | Output: GRATIS" -ForegroundColor Green
        }
    }
}
catch {
    $erroVerificacao = $true
    Write-Host "  [!] Nao foi possivel verificar o preco (sem internet ou API fora)." -ForegroundColor DarkYellow
    Write-Host "  Iniciando mesmo assim..." -ForegroundColor DarkYellow
}

Write-Host ""
Write-Host "  ----------------------------------------" -ForegroundColor Cyan
Write-Host "  Iniciando OpenClaude..." -ForegroundColor Cyan
Write-Host "  ----------------------------------------" -ForegroundColor Cyan
Write-Host ""

# Configurar OpenRouter (forcar modelo gratuito)
$env:CLAUDE_CODE_USE_OPENAI = "1"
$env:OPENAI_BASE_URL = "https://openrouter.ai/api/v1"
$env:OPENAI_API_KEY = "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"
$env:OPENAI_MODEL = "qwen/qwen3.6-plus:free"

# Iniciar o OpenClaude
openclaude
