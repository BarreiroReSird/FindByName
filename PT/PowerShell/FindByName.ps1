# FindByName - Versao PowerShell (PT)
# Autor: Carlos 'ReSird' Barreiro
# GitHub: @BarreiroReSird
#
# Ferramenta de pesquisa de ficheiros e pastas em todas as unidades do Windows.
# Cria atalhos (.lnk) para os itens encontrados no Ambiente de Trabalho.
#
# Script de Pesquisa Avancado com Entrada de Utilizador e Criacao de Atalhos

Write-Host ""
Write-Host "  ============================================" -ForegroundColor Cyan
Write-Host "            F I N D B Y N A M E" -ForegroundColor White
Write-Host "  ============================================" -ForegroundColor Cyan
Write-Host "  Pesquisa de Ficheiros/Pastas" -ForegroundColor Gray
Write-Host "  por Carlos 'ReSird' Barreiro" -ForegroundColor Gray
Write-Host "  ============================================" -ForegroundColor Cyan
Write-Host ""

# Obter termo de pesquisa do utilizador
do {
    $searchTerm = Read-Host "Introduza o nome da pasta/ficheiro a procurar (nao distingue maiusculas)"
    if ([string]::IsNullOrWhiteSpace($searchTerm)) {
        Write-Host "Por favor introduza um termo de pesquisa valido." -ForegroundColor Red
    }
} while ([string]::IsNullOrWhiteSpace($searchTerm))

Write-Host "Pesquisa por '$searchTerm' em todas as unidades em curso..." -ForegroundColor Yellow
Write-Host "Pode demorar alguns minutos..." -ForegroundColor Yellow

# Inicializar vetor de resultados
$allResults = @()

# Escapar caracteres especiais do termo (ex.: * ? [ ]) para serem tratados como texto literal
$namePattern = "*$([System.Management.Automation.WildcardPattern]::Escape($searchTerm))*"

# Obter todas as unidades disponiveis
$drives = Get-PSDrive -PSProvider FileSystem

foreach ($drive in $drives) {
    $drivePath = "$($drive.Name):\"
    Write-Host "Pesquisa em $drivePath em curso..." -ForegroundColor Cyan
    
    try {
        # Pesquisa de pastas e ficheiros (exclui pastas de sistema com baixa prioridade)
        $items = Get-ChildItem -Path $drivePath -Recurse -ErrorAction SilentlyContinue | 
                Where-Object { $_.Name -like $namePattern } |
                Where-Object { 
                    # Ignora pastas de sistema do Windows (baixa prioridade)
                    $_.FullName -notlike "*\Windows\*" -and 
                    $_.FullName -notlike "*\Program Files\*" -and 
                    $_.FullName -notlike "*\Program Files (x86)\*" -and
                    $_.FullName -notlike "*\ProgramData\*"
                }
        
        $allResults += $items
    }
    catch {
        Write-Host "Erro no acesso a $drivePath : $($_.Exception.Message)" -ForegroundColor Red
    }
}

if ($allResults.Count -gt 0) {
    Write-Host "`n=== RESULTADOS DA PESQUISA ===" -ForegroundColor Green
    Write-Host "Foram encontrados $($allResults.Count) itens que correspondem a '$searchTerm':`n" -ForegroundColor Cyan
    
    foreach ($item in $allResults) {
        $type = if ($item.PSIsContainer) { "Pasta" } else { "Ficheiro" }
        Write-Host "$type : $($item.FullName)" -ForegroundColor White
        Write-Host "   Criado a: $($item.CreationTime)" -ForegroundColor Gray
        Write-Host "   Modificado a: $($item.LastWriteTime)" -ForegroundColor Gray
        Write-Host ""
    }
    
    # Travao de seguranca: se houver demasiados resultados, pedir confirmacao antes de criar atalhos
    $maxResults = 200
    if ($allResults.Count -gt $maxResults) {
        Write-Host "`nAtencao: foram encontrados $($allResults.Count) itens (mais de $maxResults)." -ForegroundColor Yellow
        Write-Host "Criar tantos atalhos pode demorar e encher o Ambiente de Trabalho." -ForegroundColor Yellow
        $confirm = Read-Host "Continuar? (S/N)"
        if ($confirm -ne "S" -and $confirm -ne "s") {
            Write-Host "Operacao cancelada pelo utilizador. Nenhum atalho foi criado." -ForegroundColor Red
            Write-Host "`nPesquisa concluida!" -ForegroundColor Green
            exit
        }
    }
    
    # Criar pasta de atalhos no Ambiente de Trabalho
    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $shortcutsFolder = "$([Environment]::GetFolderPath('Desktop'))\Resultados_Pesquisa_$timestamp"
    
    try {
        New-Item -Path $shortcutsFolder -ItemType Directory -Force | Out-Null
        Write-Host "`n=== CRIACAO DE ATALHOS ===" -ForegroundColor Green
        Write-Host "Atalhos a criar em: $shortcutsFolder" -ForegroundColor Cyan
        
        # Criar objeto Shell para atalhos
        $shell = New-Object -ComObject WScript.Shell
        
        foreach ($item in $allResults) {
            # Gerar nome do atalho (encurtado se for demasiado longo)
            $originalName = $item.Name
            $shortcutName = if ($originalName.Length -gt 50) { 
                $originalName.Substring(0, 47) + "..." 
            } else { 
                $originalName 
            }
            
            # Garantir nome de atalho unico
            $shortcutPath = "$shortcutsFolder\$shortcutName.lnk"
            $counter = 1
            while (Test-Path $shortcutPath) {
                $shortcutPath = "$shortcutsFolder\$shortcutName($counter).lnk"
                $counter++
            }
            
            # Criar atalho
            $shortcut = $shell.CreateShortcut($shortcutPath)
            $shortcut.TargetPath = $item.FullName
            $shortcut.WorkingDirectory = $item.DirectoryName
            $shortcut.Description = "Resultado da pesquisa por '$searchTerm' - $($item.FullName)"
            $shortcut.Save()
            
            Write-Host "Atalho criado: $(Split-Path $shortcutPath -Leaf)" -ForegroundColor Gray
        }
        
        # Exportar lista de resultados para CSV (UTF-8 com BOM para o Excel ler acentos corretamente)
        $csvPath = "$shortcutsFolder\results.csv"
        $csvLines = @('"Nome","Tipo","Caminho"')
        foreach ($item in $allResults) {
            $csvType = if ($item.PSIsContainer) { "Pasta" } else { "Ficheiro" }
            $csvLines += '"{0}","{1}","{2}"' -f $item.Name, $csvType, $item.FullName
        }
        $utf8Bom = New-Object System.Text.UTF8Encoding -ArgumentList $true
        [System.IO.File]::WriteAllLines($csvPath, $csvLines, $utf8Bom)
        
        Write-Host "`n=== CONCLUIDO ===" -ForegroundColor Green
        Write-Host "Total de atalhos criados: $($allResults.Count)" -ForegroundColor Cyan
        Write-Host "Pasta de atalhos: $shortcutsFolder" -ForegroundColor Cyan
        Write-Host "Lista de resultados exportada para: $csvPath" -ForegroundColor Cyan
        Write-Host "Ja pode aceder a todos os itens encontrados a partir da pasta de atalhos." -ForegroundColor Yellow
        
        # Perguntar se o utilizador quer abrir a pasta de atalhos
        $openFolder = Read-Host "`nAbrir pasta de atalhos? (S/N)"
        if ($openFolder -eq "S" -or $openFolder -eq "s") {
            explorer $shortcutsFolder
        }
        
    }
    catch {
        Write-Host "Erro na criacao de atalhos: $($_.Exception.Message)" -ForegroundColor Red
    }
    
} else {
    Write-Host "`nNao foram encontrados itens que correspondam a '$searchTerm'." -ForegroundColor Red
    Write-Host "Sugestoes:" -ForegroundColor Yellow
    Write-Host "- Experimente termos de pesquisa diferentes"
    Write-Host "- Verifique a ortografia"
    Write-Host "- O item pode estar numa pasta de sistema protegida"
}

Write-Host "`nPesquisa concluida!" -ForegroundColor Green
