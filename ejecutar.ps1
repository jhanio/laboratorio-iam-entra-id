<#
  Ejecuta el laboratorio completo, con una pausa en cada etapa para revisar el portal.
  Uso: ./ejecutar.ps1
#>
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

$modulos = 'Microsoft.Graph.Users', 'Microsoft.Graph.Users.Actions', 'Microsoft.Graph.Groups',
    'Microsoft.Graph.Identity.DirectoryManagement'
foreach ($modulo in $modulos) {
    if (-not (Get-Module -ListAvailable -Name $modulo)) {
        Write-Host "Instalando $modulo..."
        Install-Module $modulo -Scope CurrentUser
    }
}

$tenant = Read-Host 'Tenant ID de tu directorio de pruebas'
Connect-MgGraph -TenantId $tenant -NoWelcome -Scopes 'User.ReadWrite.All', 'User.RevokeSessions.All',
    'Group.ReadWrite.All', 'Domain.Read.All'

try {
    Write-Host "`n1. Simulacion: no cambia nada" -ForegroundColor Cyan
    ./laboratorio-jml.ps1 -Csv ./1-altas.csv
    Read-Host 'Pulsa Enter para crear los usuarios'

    Write-Host "`n2. Altas" -ForegroundColor Cyan
    ./laboratorio-jml.ps1 -Csv ./1-altas.csv -Aplicar
    Read-Host 'Espera dos minutos, revisa el portal y pulsa Enter para el cambio de puesto'

    Write-Host "`n3. Cambio de puesto" -ForegroundColor Cyan
    ./laboratorio-jml.ps1 -Csv ./2-cambios.csv -Aplicar
    Read-Host 'Revisa el portal y pulsa Enter para la baja'

    Write-Host "`n4. Baja" -ForegroundColor Cyan
    ./laboratorio-jml.ps1 -Csv ./3-bajas.csv -Aplicar
    Write-Host "`nListo. El detalle esta en registro-auditoria.csv" -ForegroundColor Green
}
finally {
    Disconnect-MgGraph | Out-Null
}
