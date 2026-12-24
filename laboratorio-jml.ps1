<#
  Laboratorio JML (Joiner, Mover, Leaver) en Microsoft Entra ID
  Lee un CSV tipo RR.HH. y ejecuta altas, cambios de puesto y bajas.

  Simular (no cambia nada):  ./laboratorio-jml.ps1 -Csv ./1-altas.csv
  Ejecutar de verdad:        ./laboratorio-jml.ps1 -Csv ./1-altas.csv -Aplicar

  Usar solo en un tenant de pruebas, con usuarios inventados.
#>
param(
    [Parameter(Mandatory)] [string] $Csv,
    [switch] $Aplicar,
    [string] $Registro = './registro-auditoria.csv'
)

$ErrorActionPreference = 'Stop'

# Que grupo le toca a cada area (RBAC: el permiso sale del area, no de la persona)
$GrupoPorArea = @{
    'Creditos' = 'GRP-Creditos'
    'Finanzas' = 'GRP-Finanzas'
    'Sistemas' = 'GRP-Sistemas'
}

function Write-Registro($Accion, $Usuario, $Detalle, $Resultado) {
    [pscustomobject]@{
        Fecha     = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
        Accion    = $Accion
        Usuario   = $Usuario
        Detalle   = $Detalle
        Resultado = $Resultado
    } | Export-Csv -Path $Registro -Append -NoTypeInformation -Encoding utf8
    Write-Host "[$Resultado] $Accion $Usuario - $Detalle"
}

function New-ClaveTemporal {
    # 16 caracteres al azar mas un final fijo que asegura mayuscula, minuscula, numero y simbolo
    $letras = [char[]]'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789'
    $azar = 1..16 | ForEach-Object {
        $letras[[System.Security.Cryptography.RandomNumberGenerator]::GetInt32($letras.Length)]
    }
    (-join $azar) + 'aA7!'
}

function Get-Usuario($Upn) {
    Get-MgUser -Filter "userPrincipalName eq '$Upn'" -Property Id, UserPrincipalName, Department, AccountEnabled
}

function Get-GrupoDeArea($Area) {
    $nombre = $GrupoPorArea[$Area]
    if (-not $nombre) { throw "El area '$Area' no tiene grupo asignado" }
    $grupo = Get-MgGroup -Filter "displayName eq '$nombre'" | Select-Object -First 1
    if (-not $grupo) {
        $grupo = New-MgGroup -DisplayName $nombre -MailEnabled:$false -MailNickname $nombre -SecurityEnabled
    }
    $grupo
}

function Get-GruposDelLab($UserId) {
    # Solo toca los grupos de este laboratorio, nunca otros
    foreach ($nombre in $GrupoPorArea.Values) {
        $grupo = Get-MgGroup -Filter "displayName eq '$nombre'" | Select-Object -First 1
        if ($grupo -and ((Get-MgGroupMember -GroupId $grupo.Id -All).Id -contains $UserId)) { $grupo }
    }
}

function Invoke-Alta($Fila, $Upn) {
    if (Get-Usuario $Upn) { throw 'El usuario ya existe' }
    $clave = New-ClaveTemporal
    $datos = @{
        AccountEnabled    = $true
        DisplayName       = "$($Fila.Nombre) $($Fila.Apellido)"
        GivenName         = $Fila.Nombre
        Surname           = $Fila.Apellido
        UserPrincipalName = $Upn
        MailNickname      = $Fila.Usuario
        JobTitle          = $Fila.Cargo
        Department        = $Fila.Area
        PasswordProfile   = @{ Password = $clave; ForceChangePasswordNextSignIn = $true }
    }
    $grupo = Get-GrupoDeArea $Fila.Area
    $nuevo = New-MgUser @datos
    # La clave sale solo en pantalla: nunca se guarda en el registro
    Write-Host "    Clave temporal de $($Upn): $clave" -ForegroundColor Yellow
    New-MgGroupMember -GroupId $grupo.Id -DirectoryObjectId $nuevo.Id
}

function Invoke-Cambio($Fila, $Upn) {
    $usuario = Get-Usuario $Upn
    if (-not $usuario) { throw 'El usuario no existe' }
    $destino = Get-GrupoDeArea $Fila.Area
    $actuales = @(Get-GruposDelLab $usuario.Id)

    # Primero se quita el acceso anterior: evita que la persona acumule permisos
    foreach ($grupo in $actuales | Where-Object Id -ne $destino.Id) {
        Remove-MgGroupMemberByRef -GroupId $grupo.Id -DirectoryObjectId $usuario.Id
    }
    Update-MgUser -UserId $usuario.Id -Department $Fila.Area -JobTitle $Fila.Cargo
    if ($actuales.Id -notcontains $destino.Id) {
        New-MgGroupMember -GroupId $destino.Id -DirectoryObjectId $usuario.Id
    }
}

function Invoke-Baja($Upn) {
    $usuario = Get-Usuario $Upn
    if (-not $usuario) { throw 'El usuario no existe' }
    # El orden importa: bloquear, cerrar sesiones y recien despues quitar grupos
    Update-MgUser -UserId $usuario.Id -AccountEnabled:$false
    Revoke-MgUserSignInSession -UserId $usuario.Id | Out-Null
    foreach ($grupo in @(Get-GruposDelLab $usuario.Id)) {
        Remove-MgGroupMemberByRef -GroupId $grupo.Id -DirectoryObjectId $usuario.Id
    }
}

# --- Programa principal ---
if (-not (Get-MgContext)) { throw 'Primero conectate con Connect-MgGraph (ver README)' }
$dominio = (Get-MgDomain -All | Where-Object IsInitial).Id

foreach ($fila in Import-Csv -Path $Csv) {
    $upn = "$($fila.Usuario)@$dominio"
    $detalle = "$($fila.Cargo) / $($fila.Area)"
    if ($fila.Accion -notin 'Alta', 'Cambio', 'Baja') {
        Write-Registro $fila.Accion $upn 'Accion no reconocida' 'ERROR'
        continue
    }
    if (-not $Aplicar) {
        Write-Registro $fila.Accion $upn $detalle 'SIMULADO'
        continue
    }
    try {
        switch ($fila.Accion) {
            'Alta'   { Invoke-Alta $fila $upn }
            'Cambio' { Invoke-Cambio $fila $upn }
            'Baja'   { Invoke-Baja $upn }
        }
        Write-Registro $fila.Accion $upn $detalle 'OK'
    }
    catch {
        Write-Registro $fila.Accion $upn $_.Exception.Message 'ERROR'
    }
}
