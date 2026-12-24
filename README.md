# Laboratorio IAM: altas, cambios y bajas en Microsoft Entra ID

Laboratorio personal que automatiza el ciclo de vida de identidades (Joiner, Mover, Leaver). Un archivo CSV hace de Recursos Humanos y un script de PowerShell ejecuta los cambios con Microsoft Graph.

Todos los usuarios son inventados y el tenant es de pruebas. El script se elaboró con ayuda de IA (Claude).

## Estado

- [x] Script probado con un Entra ID simulado: altas, cambio, baja y rechazo de usuarios duplicados
- [ ] Ejecución en el tenant de pruebas
- [ ] Capturas en [`evidencias/`](evidencias/)

## Qué demuestra

| Momento | Caso | Qué hace el script | Principio |
| --- | --- | --- | --- |
| Alta | Ana, Luis y Rosa ingresan | Crea la cuenta, da clave temporal y asigna el grupo de su área | Acceso basado en roles (RBAC) |
| Cambio | Ana pasa de Créditos a Finanzas | Quita el grupo anterior y asigna el nuevo | Mínimo privilegio |
| Baja | Luis deja la empresa | Bloquea la cuenta, revoca sesiones y quita grupos | Revocación oportuna |

Cada acción queda en `registro-auditoria.csv` con fecha, usuario y resultado. Las claves nunca se guardan ahí.

## Cómo ejecutarlo

### 1. Preparar

Abre PowerShell 7 en la carpeta del laboratorio e instala los módulos (solo la primera vez):

```powershell
Install-Module Microsoft.Graph.Users, Microsoft.Graph.Users.Actions, Microsoft.Graph.Groups, Microsoft.Graph.Identity.DirectoryManagement -Scope CurrentUser
```

### 2. Conectarte

Copia el id. de inquilino (tenant ID) desde la página de información general de Entra ID y pégalo cuando el comando lo pida:

```powershell
$tenant = Read-Host 'Tenant ID'
Connect-MgGraph -TenantId $tenant -Scopes 'User.ReadWrite.All','User.RevokeSessions.All','Group.ReadWrite.All','Domain.Read.All'
```

Acepta los permisos con la cuenta administradora de tu tenant de pruebas.

### 3. Altas

```powershell
./laboratorio-jml.ps1 -Csv ./1-altas.csv            # simula, no cambia nada
./laboratorio-jml.ps1 -Csv ./1-altas.csv -Aplicar   # ejecuta
```

Comprueba en el portal que existen los tres usuarios y que cada uno está en su grupo. Espera un par de minutos antes de seguir, porque Entra ID tarda en propagar los cambios.

### 4. Cambio de puesto

```powershell
./laboratorio-jml.ps1 -Csv ./2-cambios.csv -Aplicar
```

Comprueba que Ana está en `GRP-Finanzas` y ya no en `GRP-Creditos`.

### 5. Baja

```powershell
./laboratorio-jml.ps1 -Csv ./3-bajas.csv -Aplicar
```

Comprueba que la cuenta de Luis está deshabilitada y sin grupos. Intenta iniciar sesión con ella: debe rechazarte.

### 6. Cerrar

```powershell
Disconnect-MgGraph
```

## Evidencias que conviene capturar

1. Los tres usuarios creados
2. Los miembros de `GRP-Finanzas` antes y después del cambio de Ana
3. La cuenta de Luis deshabilitada
4. El registro de auditoría de Entra ID con esas acciones

Antes de publicar, tapa el tenant ID, tu correo y las claves temporales. No subas `registro-auditoria.csv` sin revisar el dominio que aparece en él.

## Preguntas de entrevista que responde

- **¿Por qué no borrar la cuenta de inmediato?** Porque puede hacer falta para una auditoría o para recuperar información. Primero se bloquea y luego se elimina según la política.
- **¿Por qué revocar sesiones si ya se bloqueó la cuenta?** Porque la persona podría tener sesiones abiertas. Revocar invalida sus tokens de renovación.
- **¿Por qué dar permisos por grupo?** Porque así el acceso depende del puesto, y revisarlo o quitarlo es más simple.
- **¿Cuál es el riesgo en un cambio de puesto?** Que la persona conserve permisos antiguos. Por eso el script quita el grupo anterior.

## Referencia

- [Revocar el acceso de un usuario en Microsoft Entra ID](https://learn.microsoft.com/en-us/entra/identity/users/users-revoke-access)
